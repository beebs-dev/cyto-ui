import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:flutter_highlight/themes/monokai-sublime.dart';
import 'package:oligotool/alignment_view.dart';
import 'package:oligotool/api.dart';
import 'package:oligotool/bioutil.dart';
import 'package:oligotool/fasta.dart';
import 'package:oligotool/restriction_enzymes.dart';
import 'package:oligotool/sequence_database.dart';
import 'package:pie_chart/pie_chart.dart';

class EditorView extends ConsumerStatefulWidget {
  // example comment
  final String initialText;

  const EditorView({
    this.initialText =
        '>foo/bar\nATTTTTTTTGAATTCAGGAATGCCCCCAG\n\n>foo/baz\nGCCCAGGCCATGGTTAGGTTGAGCC',
    //'>foo/bar // [START section1]\nasdfasdf\nasdfasdf\nasdfasdf\nATTTTTTTTGAATTCAGGAATGCCCCCAG\n// [END section1]\n>foo/baz\nGCCCAGGCCATGGTTAGGTTGAGCC',
    super.key,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _EditorViewState();
}

class _EditorViewState extends ConsumerState<EditorView> {
  final _focusNode = FocusNode();
  final _scrollController = ScrollController();

  // assigned in initState
  late CodeController _controller;

  List<Sequence> _sequences = [];

  @override
  void initState() {
    super.initState();
    _controller = CodeController(
      text: widget.initialText, // Initial code
      language: fasta,
      namedSectionParser: const BracketsStartEndNamedSectionParser(),
      //visibleSectionNames: {},
      //readOnlySectionNames: {'section1'},
    );
    _sequences = parseSequences(widget.initialText);
  }

  Widget _buildTextEdit() {
    final cardColor = Theme.of(context).cardColor;
    return GestureDetector(
      onTap: () {
        _focusNode.requestFocus();
        _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length));
      },
      child: IntrinsicHeight(
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,
          child: MouseRegion(
            cursor: SystemMouseCursors.text,
            child: SingleChildScrollView(
              controller: _scrollController,
              child: CodeTheme(
                data: CodeThemeData(styles: {
                  ...monokaiSublimeTheme,
                  'root': TextStyle(
                    backgroundColor: Theme.of(context).canvasColor,
                    color: Color(0xfff8f8f2),
                    fontFamily: kFont,
                    fontSize: 14.0,
                  ),
                  'id': monokaiSublimeTheme['meta']!,
                  ...Map.fromEntries(restrictionEnzymes
                      .map((e) => e.sites
                              .asMap()
                              .entries
                              .where((m) =>
                                  m.value.sequence.length >=
                                  kMinRestrictionEnzymeLength)
                              .map((m) {
                            final key = '${e.name}-${m.key}';
                            final hashCode = key.hashCode;
                            late Color bg;
                            var h = hashCode;
                            final minLuminance =
                                cardColor.computeLuminance() + 0.1;
                            double distance;
                            double lum;
                            var i = hashCode.hashCode;
                            do {
                              h = h ^ i.hashCode;
                              i += 1;
                              bg = Color((h * 0xFFFFFF).toInt()).withAlpha(32);
                              final dr = (bg.r - cardColor.r).abs();
                              final dg = (bg.g - cardColor.g).abs();
                              final db = (bg.b - cardColor.b).abs();
                              distance = sqrt(dr * dr + dg * dg + db * db);
                              lum = bg.computeLuminance();
                            } while (lum < minLuminance || distance < 0.35);
                            print('$key: $bg, $lum, $distance');
                            Color fg =
                                Color((~h * 0xFFFFFF).toInt()).withAlpha(255);
                            //double distance;
                            //do {
                            //  h = (h * 0x5DEECE66D + 0xB) & ((1 << 48) - 1);
                            //  fg = Color((h * 0xFFFFFF).toInt()).withAlpha(255);
                            //  final dr = (fg.r - bg.r).abs();
                            //  final dg = (fg.g - bg.g).abs();
                            //  final db = (fg.b - bg.b).abs();
                            //  distance = sqrt(dr * dr + dg * dg + db * db);
                            //} while (distance < 0.7);
                            return MapEntry(
                                key,
                                monokaiSublimeTheme['keyword']!.copyWith(
                                  color: fg,
                                  background: Paint()
                                    ..color = bg
                                    ..style = PaintingStyle.fill,
                                ));
                          }))
                      .expand((e) => e)),
                  ...'ATGC'.split('').asMap().map((k, v) => MapEntry(
                        v,
                        TextStyle(color: colorForBase(v)),
                      )),
                }),
                child: CodeField(
                  focusNode: _focusNode,
                  controller: _controller,
                  gutterStyle: GutterStyle(
                    textStyle: TextStyle(
                      fontSize: 14.0,
                      fontFamily: kFont,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.right,
                    showErrors: true,
                    showFoldingHandles: true,
                    showLineNumbers: true,
                  ),
                  onChanged: (text) => setState(() {
                    // FIXME: onChanged is not called when text is cut!
                    _sequences = parseSequences(_controller.fullText);
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Map<String, double> get _pieChartDataMap =>
      calcPieChart(_sequences.map((seq) => seq.data));

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(4.0),
          child: Container(
            color: Theme.of(context).cardColor,
            height: 128,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _sequences.isEmpty
                              ? 'No sequences'
                              : '${_sequences.length} sequence${_sequences.length > 1 ? 's' : ''}',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontFamily: kFont,
                                  ),
                        ),
                        AnimatedOpacity(
                          opacity: _sequences.isEmpty ? 0 : 0.5,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          child: Text(
                            '${_sequences.fold(0, (p, c) => p + c.data.length)} total bp',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.white,
                                      fontFamily: kFont,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  PieChart(
                    dataMap: _pieChartDataMap,
                    colorList: 'ATGC'.split('').map(colorForBase).toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
        /*
        Padding(
          padding: const EdgeInsets.all(4.0),
          child: Container(
            color: Theme.of(context).canvasColor,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Material(
                      color: Theme.of(context).canvasColor,
                      child: InkWell(
                        onTap: () {},
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(
                            Icons.copy,
                            size: 18,
                          ),
                        ),
                      ))
                ],
              ),
            ),
          ),
        ),*/
        Padding(
          padding: const EdgeInsets.all(4.0),
          child: Container(
            color: Theme.of(context).cardColor,
            child: Row(
              children: [
                Row(
                  children: [
                    Tooltip(
                      message: 'Reverse all sequences',
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextButton(
                          onPressed: () => setState(() {
                            final selection = _controller.selection;
                            _controller.fullText =
                                processReverse(_controller.fullText);
                            _sequences = parseSequences(_controller.fullText);
                            _focusNode.requestFocus();
                            try {
                              _controller.selection = selection;
                            } catch (e) {
                              print('Error restoring selection: $e');
                            }
                          }),
                          child: Text(
                            'Reverse',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontFamily: kFont,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ),
                      ),
                    ),
                    Tooltip(
                      message: 'Complement all sequences',
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextButton(
                          onPressed: () => setState(() {
                            final selection = _controller.selection;
                            _controller.fullText =
                                processComplement(_controller.fullText);
                            _sequences = parseSequences(_controller.fullText);
                            _focusNode.requestFocus();
                            try {
                              _controller.selection = selection;
                            } catch (e) {
                              print('Error restoring selection: $e');
                            }
                          }),
                          child: Text(
                            'Complement',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontFamily: kFont,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
        Expanded(
          child: _buildTextEdit(),
        ),
      ],
    );
  }
}
