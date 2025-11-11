// ignore_for_file: use_string_buffers

import 'dart:ui';

import 'package:charcode/ascii.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:highlight/highlight_core.dart';
import 'package:tuple/tuple.dart';
import 'package:meta/meta.dart';
import 'package:characters/characters.dart';
import 'package:equatable/equatable.dart';
import 'package:collection/collection.dart';

/// The semantics of a line from the perspective of a sequence
/// of similar lines that can form a foldable block.
enum LineSemantics {
  /// A blank line or line with only whitespace characters.
  blank,

  /// A line with only a single-line comment and possibly
  /// whitespace characters before it.
  singleLineComment,

  /// A line that is completely inside of a multiline comment.
  /// And possibly whitespaces around it.
  multilineComment,

  /// A line containing any keyword with [KeywordSemantics.import]
  /// and possibly other entities that do not terminate an import block.
  import,

  /// A line containing any keyword with [KeywordSemantics.possibleImport]
  /// but not [KeywordSemantics.import], and possibly other entities
  /// that do not terminate an import block.
  possibleImport,

  /// Content that can terminate a single-line comment sequence
  /// and an import sequence.
  /// These are:
  /// - Keywords without [KeywordSemantics.import] or
  ///   [KeywordSemantics.possibleImport].
  /// - Multiline comments.
  singleLineCommentAndImportTerminator,

  /// Content that can terminate a single-line comment sequence
  /// but cannot terminate an import sequence.
  /// These are any non-whitespace characters.
  singleLineCommentTerminator,
}

@immutable
class CodeLines with EquatableMixin {
  final List<CodeLine> lines;

  const CodeLines(this.lines);

  static const empty = CodeLines([
    CodeLine(
      text: '',
      textRange: TextRange.collapsed(0),
      indent: 0,
    ),
  ]);

  CodeLine operator [](int i) => lines[i];

  int get length => lines.length;

  /// Returns the 0-based line number of the character at [characterIndex].
  ///
  /// [characterIndex] can be from 0 to length inclusive.
  /// If it is equal to length, it means the cursor at the end of the text.
  ///
  /// Other values throw [RangeError].
  int characterIndexToLineIndex(int characterIndex) {
    int lowerLine = 0;
    int upperLine = lines.length - 1;

    while (true) {
      final lowerCharacter = lines[lowerLine].textRange.start;
      final upperCharacter = lines[upperLine].textRange.end;

      if (upperCharacter == lowerCharacter) {
        return lowerLine; // Empty line case, avoid division by zero.
      }

      // Linear interpolation search.
      final lineIndex = lowerLine +
          ((upperLine - lowerLine) *
                  (characterIndex - lowerCharacter) /
                  (upperCharacter - lowerCharacter))
              .floor();

      final line = lines[lineIndex];

      if (characterIndex < line.textRange.start) {
        // Character is before the current line. Next search before it.
        upperLine = lineIndex - 1;
        continue;
      }

      if (characterIndex > line.textRange.end) {
        // Character is after this line. Next search after it.
        lowerLine = lineIndex + 1;
        continue;
      }

      if (characterIndex == line.textRange.end) {
        if (line.text.characters.lastOrNull == '\n') {
          // Character is just after this string's \n, it is the next line.
          return lineIndex + 1;
        }
      }

      return lineIndex;
    }
  }

  @override
  List<Object> get props => [
        lines,
      ];
}

/// A base class for parsers that go through some representation
/// of code to parse blocks from it.
///
/// This object accumulates data in its fields as the parsing progresses.
abstract class AbstractFoldableBlockParser {
  /// Valid blocks by the end of the parsing.
  final blocks = <FoldableBlock>[];

  /// Invalid blocks by the end of the parsing.
  /// These can be used for error highlighting.
  final invalidBlocks = <InvalidFoldableBlock>[];

  /// The stack of blocks open at any moment as the parsing progresses.
  final _startedBlocks = <_StartedFoldableBlock>[];

  /// A semantics for each line.
  /// Used when grouping sequential imports and single line comments.
  final _linesWithSemantics = <_LineWithSemantics>[];

  void parse({
    required Result highlighted,
    required Set<Object?> serviceCommentsSources,
    required CodeLines lines,
  });

  /// Records that a block has started at [line].
  @protected
  void startBlock(int line, FoldableBlockType type) {
    _startedBlocks.add(
      _StartedFoldableBlock(line: line, type: type),
    );
  }

  /// Checks if the block has started and it is its turn to terminate at [line].
  /// Creates a [FoldableBlock] if alright and [InvalidFoldableBlock] otherwise.
  @protected
  void endBlock(int line, FoldableBlockType type) {
    final started = _startedBlocks.lastOrNull;

    if (started == null || started.type != type) {
      invalidBlocks.add(
        InvalidFoldableBlock(
          endLine: line,
          type: type,
        ),
      );
      return;
    }

    if (line != started.line) {
      blocks.add(
        FoldableBlock(
          firstLine: started.line,
          lastLine: line,
          type: type,
        ),
      );
    }

    _startedBlocks.removeLast();
  }

  /// Records the semantic for the given line.
  /// Must be called in ascending order for lines.
  @protected
  void submitLine(int index, LineSemantics semantics) {
    _linesWithSemantics.add(
      _LineWithSemantics(
        index: index,
        semantics: semantics,
      ),
    );
  }

  /// Terminates a sequence of import lines if one was started above.
  ///
  /// An import block is a block that:
  /// - Starts with import or possibleImport line.
  /// - Ends with import or possibleImport line.
  /// - Has at least one import line.
  /// - Only can have import, possibleImport, blank, singleLineComment lines.
  ///
  /// [lineIndex] is the current line that does not have import statements.
  /// So the latest possible import line is [lineIndex] - 1.
  @protected
  void endImportSequenceIfAny(int lineIndex) {
    // We can have many possibleImport lines that add to the block range,
    // but at least one true import line is required for the block.
    bool importFound = false;
    int? first; // Min line index of the block.
    int? last; // Max line index of the block.

    // Called if the block upper bound is found. Adds if it is a valid block.
    void addIfFound() {
      if (first == null || !importFound || last == first) {
        return;
      }

      blocks.add(
        FoldableBlock(
          firstLine: first,
          lastLine: last!,
          type: FoldableBlockType.imports,
        ),
      );
    }

    int i = lineIndex;

    for (final line in _linesWithSemantics.reversed) {
      if (line.index != --i) {
        // A gap in submitted lines. This happens with uninterpreted blocks.
        // They should break the block.
        addIfFound();
        return;
      }

      if (line.semantics == LineSemantics.import) {
        importFound = true;
      }

      switch (line.semantics) {
        case LineSemantics.import:
        case LineSemantics.possibleImport:
          first = line.index;
          last ??= line.index;
          break;

        case LineSemantics.singleLineCommentAndImportTerminator:
          addIfFound();
          return;

        case LineSemantics.blank:
        case LineSemantics.multilineComment:
        case LineSemantics.singleLineComment:
        case LineSemantics.singleLineCommentTerminator:
          break; // no op
      }
    }

    addIfFound();
  }

  /// Terminates a single-line comment sequence if one was started above.
  ///
  /// A single-line comment block is a block that:
  /// - Starts and ends with lines with [LineSemantics.singleLineComment].
  /// - Can only contain [LineSemantics.singleLineComment]
  ///   and [LineSemantics.blank] inside.
  ///
  /// [lineIndex] is the current line that is not
  /// [LineSemantics.singleLineComment].
  /// So the latest possible block line is [lineIndex] - 1.
  @protected
  void endCommentSequenceIfAny(int lineIndex) {
    int? first; // Min line index of the block.
    int? last; // Max line index of the block.

    // Called if the block upper bound is found. Adds if it is a valid block.
    void addIfFound() {
      if (first == null || last == first) {
        return;
      }

      blocks.add(
        FoldableBlock(
          firstLine: first,
          lastLine: last!,
          type: FoldableBlockType.singleLineComment,
        ),
      );
    }

    int i = lineIndex;

    for (final line in _linesWithSemantics.reversed) {
      if (line.index != --i) {
        // A gap in submitted lines. This happens with uninterpreted blocks.
        // They should break the block.
        addIfFound();
        return;
      }

      switch (line.semantics) {
        case LineSemantics.singleLineComment:
          first = line.index;
          last ??= line.index;
          break;

        case LineSemantics.blank:
          break;

        default: // ignore: no_default_cases
          addIfFound();
          return;
      }
    }

    addIfFound();
  }

  /// Terminates all open blocks.
  /// Called when the parsing is otherwise finished.
  @protected
  void finalize() {
    final lastLinePlusOne = (_linesWithSemantics.lastOrNull?.index ?? 0) + 1;
    endCommentSequenceIfAny(lastLinePlusOne);
    endImportSequenceIfAny(lastLinePlusOne);

    for (final started in _startedBlocks) {
      invalidBlocks.add(
        InvalidFoldableBlock(
          startLine: started.line,
          type: started.type,
        ),
      );
    }
    _startedBlocks.clear();

    blocks.sortByStartLine();
    blocks.joinIntersecting();
    invalidBlocks.sortByStartOrEndLine();
  }
}

class _StartedFoldableBlock {
  final int line;
  final FoldableBlockType type;

  const _StartedFoldableBlock({
    required this.line,
    required this.type,
  });
}

class _LineWithSemantics {
  final int index;
  final LineSemantics semantics;

  const _LineWithSemantics({
    required this.index,
    required this.semantics,
  });
}

/// A parser that iterates textual content to find foldable blocks.
abstract class TextFoldableBlockParser extends AbstractFoldableBlockParser {
  int _lineIndex = 0;

  int get lineIndex => _lineIndex;

  @protected
  void addToLineIndex(int n) => _lineIndex += n;

  /// If in the current line we found any keyword with import semantics.
  bool _foundImport = false;

  @protected
  void setFoundImport() => _foundImport = true;

  bool get foundImport => _foundImport;

  /// If in the current line we found any keyword that may or may not
  /// have import semantics depending on the context.
  bool _foundPossibleImport = false;

  @protected
  void setFoundPossibleImport() => _foundPossibleImport = true;

  /// If in the current line we found anything that terminates
  /// an import sequence.
  bool _foundImportTerminator = false;

  @protected
  void setFoundImportTerminator() => _foundImportTerminator = true;

  /// If in the current line we found a non-service single-line comment.
  bool _foundSingleLineComment = false;

  bool get foundSingleLineComment => _foundSingleLineComment;

  @protected
  void setFoundSingleLineComment() => _foundSingleLineComment = true;

  // if in the current we found a multiline comment,
  // or the line is inside of a multiline comment
  bool _foundMultilineComment = false;

  bool get foundMultilineComment => _foundMultilineComment;

  @protected
  void setFoundMultilineComment() => _foundMultilineComment = true;

  /// If in the current line we found a non-whitespace character that is
  /// not a comment.
  bool _foundNonWhitespace = false;

  bool get foundNonWhitespace => _foundNonWhitespace;

  @protected
  void setFoundNonWhitespace() => _foundNonWhitespace = true;

  @protected
  void submitCurrentLine() {
    if (_foundImport) {
      _endCommentSequence();
      _submitLineSemantics(LineSemantics.import);
      return;
    }

    if (_foundImportTerminator) {
      _endCommentSequence();
      endImportSequenceIfAny(_lineIndex);
      _submitLineSemantics(LineSemantics.singleLineCommentAndImportTerminator);
      return;
    }

    if (_foundPossibleImport) {
      _endCommentSequence();
      _submitLineSemantics(LineSemantics.possibleImport);
      return;
    }

    if (_foundSingleLineComment) {
      _submitLineSemantics(LineSemantics.singleLineComment);
      return;
    }

    if (_foundNonWhitespace) {
      _endCommentSequence();
      _submitLineSemantics(LineSemantics.singleLineCommentTerminator);
      return;
    }

    if (_foundMultilineComment) {
      _endCommentSequence();
      _submitLineSemantics(LineSemantics.multilineComment);
      return;
    }

    _submitLineSemantics(LineSemantics.blank);
  }

  @protected
  void clearLineFlags() {
    _foundMultilineComment = false;
    _foundImport = false;
    _foundPossibleImport = false;
    _foundImportTerminator = false;
    _foundSingleLineComment = false;
    _foundNonWhitespace = false;
  }

  void _endCommentSequence() => endCommentSequenceIfAny(_lineIndex);

  void _submitLineSemantics(LineSemantics semantics) {
    submitLine(_lineIndex, semantics);
  }
}

/// A parser for foldable blocks from raw text.
class FallbackFoldableBlockParser extends TextFoldableBlockParser {
  final List<String> importPrefixes;

  /// [ ['/*', '*/'] , ...]
  final List<Tuple2<String, String>> multilineCommentSequences;

  /// ['//', '#']
  final List<String> singleLineCommentSequences;

  String? _startedMultilineCommentSequence;
  int? _startedMultilineCommentLine;
  bool get _isInMultilineComment => _startedMultilineCommentSequence != null;

  /// If in a string literal the last char was a backslash.
  bool _wasBackslash = false;

  bool _isInSingleQuoteLiteral = false;
  bool _isInDoubleQuoteLiteral = false;

  bool _foundServiceSingleLineComment = false;
  bool _isLineStart = true;

  FallbackFoldableBlockParser({
    required this.importPrefixes,
    this.multilineCommentSequences = const [],
    required this.singleLineCommentSequences,
  });

  @override
  void parse({
    required Result highlighted,
    required Set<Object?> serviceCommentsSources,
    required CodeLines lines,
  }) {
    final text = _requireText(highlighted);

    _processText(
      text: text,
      serviceCommentLines: serviceCommentsSources.whereType<int>().toSet(),
      lines: lines,
    );

    finalize();
  }

  String _requireText(Result highlighted) {
    if (highlighted.nodes?.length != 1) {
      throw Exception('A single-node highlighted result is required for this.');
    }

    final text = highlighted.nodes?.first.value;
    if (text == null) {
      throw Exception('No text found in the highlighted result.');
    }

    return text;
  }

  void _processText({
    required String text,
    required Set<int> serviceCommentLines,
    required CodeLines lines,
  }) {
    String line = '';

    for (final code in text.runes) {
      line += String.fromCharCode(code);

      if (_isLineStart) {
        final lineText = lines[lineIndex].text;
        if (importPrefixes.any(lineText.startsWith)) {
          setFoundImport();
        }
      }

      switch (code) {
        case $space:
        case $tab:
        case $cr:
        case $lf:
          break;

        default:
          if (_canStartLexeme()) {
            setFoundNonWhitespace();

            for (final c in singleLineCommentSequences) {
              if (line.endsWith(c)) {
                if (!serviceCommentLines.contains(lineIndex)) {
                  setFoundSingleLineComment();
                } else {
                  // Do not trigger super's foundSingleLineComment()
                  // so this comment does not join a possible comment block.
                  _foundServiceSingleLineComment = true;
                }

                if (line.replaceFirst(c, '').trim() != '') {
                  // If there are some symbols before comment sequence,
                  // the line is a terminator for an import block.
                  setFoundImportTerminator();
                }
                break;
              }
            }

            for (final c in multilineCommentSequences) {
              if (line.endsWith(c.item1)) {
                startBlock(lineIndex, FoldableBlockType.multilineComment);
                setFoundMultilineComment();

                _startedMultilineCommentLine = lineIndex;
                _startedMultilineCommentSequence = c.item1;

                if (line.replaceFirst(c.item1, '').trim() != '') {
                  setFoundImportTerminator();
                }
                break;
              }
            }
          }

          if (_isInMultilineComment) {
            for (final c in multilineCommentSequences) {
              if (line.endsWith(c.item2) &&
                  _startedMultilineCommentSequence == c.item1) {
                endBlock(lineIndex, FoldableBlockType.multilineComment);

                if (_startedMultilineCommentLine == lineIndex &&
                    lines.lines[lineIndex].text.trim() == line.trim()) {
                  // If multiline comment terminated on the same line and
                  // the full line text doesn't contain anything except comment.
                  setFoundSingleLineComment();
                }

                if (line.trim().startsWith(c.item1) ||
                    !line.contains(c.item1)) {
                  // If the line only contains multiline comment we can reset it
                  // without any issue.
                  // It is needed if there is a single line comment afterwards:
                  // /* this is a comment  */    // and this is also a comment
                  line = '';
                }

                _startedMultilineCommentLine = null;
                _startedMultilineCommentSequence = null;
                break;
              }
            }
          }
      }

      switch (code) {
        case $lf: // Newline
          if (foundNonWhitespace &&
              !_foundSingleLineComment &&
              !foundImport &&
              !_isInMultilineComment) {
            setFoundImportTerminator();
          }

          if (_isInMultilineComment) {
            setFoundMultilineComment();
          }

          line = '';
          _isInDoubleQuoteLiteral = false;
          _isInSingleQuoteLiteral = false;
          submitCurrentLine();
          clearLineFlags();
          addToLineIndex(1);
          break;

        case $singleQuote: // '
          if (_foundSingleLineComment ||
              _wasBackslash ||
              _isInMultilineComment) {
            break;
          }
          _isInSingleQuoteLiteral = !_isInSingleQuoteLiteral;
          break;

        case $doubleQuote: // "
          if (_foundSingleLineComment ||
              _wasBackslash ||
              _isInMultilineComment) {
            break;
          }
          _isInDoubleQuoteLiteral = !_isInDoubleQuoteLiteral;
          break;

        case $openParenthesis: // (
          if (_canStartLexeme()) {
            startBlock(lineIndex, FoldableBlockType.parentheses);
          }
          break;

        case $closeParenthesis: // )
          if (_canStartLexeme()) {
            endBlock(lineIndex, FoldableBlockType.parentheses);
          }
          break;

        case $openBracket: // [
          if (_canStartLexeme()) {
            startBlock(lineIndex, FoldableBlockType.brackets);
          }
          break;

        case $closeBracket: // ]
          if (_canStartLexeme()) {
            endBlock(lineIndex, FoldableBlockType.brackets);
          }
          break;

        case $openBrace: // {
          if (_canStartLexeme()) {
            startBlock(lineIndex, FoldableBlockType.braces);
          }
          break;

        case $closeBrace: // }
          if (_canStartLexeme()) {
            endBlock(lineIndex, FoldableBlockType.braces);
          }
          break;
      }

      if (_isInLiteralSupportingSlash()) {
        if (code == $backslash) {
          _wasBackslash = !_wasBackslash;
        } else {
          _wasBackslash = false;
        }
      }
    }
  }

  bool _isInLiteralSupportingSlash() {
    return _isInSingleQuoteLiteral || _isInDoubleQuoteLiteral;
  }

  bool _isInStringLiteral() {
    return _isInSingleQuoteLiteral || _isInDoubleQuoteLiteral;
  }

  bool _canStartLexeme() {
    return !_isInStringLiteral() &&
        !_foundSingleLineComment &&
        !_isInMultilineComment;
  }

  @override
  void submitCurrentLine() {
    _foundServiceSingleLineComment = false;
    _isLineStart = true;
    super.submitCurrentLine();
  }

  bool get _foundSingleLineComment =>
      _foundServiceSingleLineComment || foundSingleLineComment;
}
