import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_context_menu/flutter_context_menu.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:oligotool/alignment.dart';
import 'package:oligotool/alignment_analysis.dart';
import 'package:oligotool/alignment_layout.dart';
import 'package:oligotool/alignment_settings.dart';
import 'package:oligotool/discrete_scroll_controller.dart';
import 'package:oligotool/sequence_database.dart';
import 'package:oligotool/sequence_finder.dart';
import 'package:oligotool/storage.dart';
import 'package:oligotool/util.dart';

const aseq =
    '>first_sequence\nACGTACGCTATCATGCGTACGACCCCCCCACGCTATCCCCCCCCCCCCCTCTAGT';
const bseq =
    '>second_sequence\nACTAGCATGCCAGGTTACGTATACCGTGCGTATATATCCCCCCCCCCCTAGTCATG';

const kFont = 'SpaceMono';
const commentDelim = ['>', ';', '#', '//', '/*', '*/', '!'];

const _kAlignmentPageState = 'alignment_page_state';

List<String> extractComments(String seq) {
  final lines = seq.split("\n");
  final comments = <String>[];
  for (final line in lines) {
    String trimmedLine = line.trim();
    if (trimmedLine.isEmpty) continue;
    if (!commentDelim.any(trimmedLine.startsWith)) continue;
    comments.add(line);
  }
  return comments;
}

String sanitizeSeq(String seq) {
  final lines = seq.split("\n");
  String result = "";
  for (int i = 0; i < lines.length; i++) {
    String line = lines[i];
    line = line.trim();
    if (line.isEmpty) continue;
    if (commentDelim.any(line.startsWith)) continue;
    result += line.toUpperCase();
  }
  return result;
}

class AlignmentViewSave {
  final List<AlignmentViewHistory> back;
  final List<AlignmentViewHistory> next;
  final AlignmentViewHistory current;

  AlignmentViewSave({
    required this.back,
    required this.next,
    required this.current,
  });

  factory AlignmentViewSave.fromJson(Map<String, dynamic> json) {
    return AlignmentViewSave(
      back: (json['b'] as List)
          .map((e) => AlignmentViewHistory.fromJson(e as Map<String, dynamic>))
          .toList(),
      next: (json['n'] as List)
          .map((e) => AlignmentViewHistory.fromJson(e as Map<String, dynamic>))
          .toList(),
      current: AlignmentViewHistory.fromJson(json['c'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'b': back.map((e) => e.toJson()).toList(),
      'n': next.map((e) => e.toJson()).toList(),
      'c': current.toJson(),
    };
  }
}

class AlignmentViewHistory {
  final List<String> inputA;
  final List<String> inputB;
  final AlignmentDirection direction;
  final SortBy sortBy;
  final SortOrder sortOrder;
  final AlignmentSettings settings;
  final double scrollOffset;

  AlignmentViewHistory({
    required this.inputA,
    required this.inputB,
    required this.direction,
    required this.sortBy,
    required this.sortOrder,
    required this.settings,
    required this.scrollOffset,
  });

  @override
  String toString() {
    return 'AlignmentViewHistory(inputA: $inputA, inputB: $inputB, direction: $direction, sortBy: $sortBy, sortOrder: $sortOrder, settings: ${settings.toString()}, scrollOffset: $scrollOffset)';
  }

  factory AlignmentViewHistory.fromJson(Map<String, dynamic> json) {
    return AlignmentViewHistory(
      inputA: List<String>.from(json['a'] as List),
      inputB: List<String>.from(json['b'] as List),
      direction: AlignmentDirection.values
          .firstWhere((e) => e.toString() == json['d']),
      sortBy: SortBy.values.firstWhere((e) => e.toString() == json['y']),
      sortOrder: SortOrder.values.firstWhere((e) => e.toString() == json['r']),
      settings: AlignmentSettings.fromJson(json['s'] as Map<String, dynamic>),
      scrollOffset: (json['o'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'a': inputA,
      'b': inputB,
      'd': direction.toString(),
      'y': sortBy.toString(),
      'r': sortOrder.toString(),
      's': settings.toJson(),
      'o': scrollOffset,
    };
  }
}

class AlignmentView extends ConsumerStatefulWidget {
  final Size textSize;

  const AlignmentView({super.key, required this.textSize});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AlignmentViewState();
}

class _AlignmentViewState extends ConsumerState<AlignmentView> {
  final _keyboardFocusNode = FocusNode();
  bool _isAltHeld = false;
  AlignmentDirection _direction = AlignmentDirection.both;
  SortBy _sortBy = SortBy.id;
  SortOrder _sortOrder = SortOrder.ascending;
  List<String> _inputA = [];
  List<String> _inputB = [];
  var _settings = AlignmentSettings();
  AlignmentLayoutResult? _hoverResult;
  final Set<String> _hoverIds = {};
  List<AlignmentViewHistory> _back = [];
  List<AlignmentViewHistory> _next = [];
  Widget? _childOverride;
  late DiscreteScrollController _scrollController;

  final _storage = secureStorage;
  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();

    _scrollController = DiscreteScrollController(
      stepSize: 4 + widget.textSize.height * 2,
    );

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      await _loadNavigation();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _saveTimer?.cancel();
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  final controller = TextEditingController();

  Future<String?> _pickSeq(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pick Sequence'),
          contentPadding: const EdgeInsets.all(0.0),
          content: SequenceFinder(),
        );
      },
    );
  }

  AlignmentDirection get direction => _direction;

  set direction(AlignmentDirection value) {
    if (_direction == value) return;
    setState(() {
      _addUndoStep();
      _direction = value;
    });
    _saveNavigation();
  }

  void _showSortMenu(BuildContext context, TapUpDetails details) {
    ContextMenu(
      entries: <ContextMenuEntry>[
        MenuItem(
          label: 'ID',
          icon: Icons.key,
          onSelected: () {
            if (_sortBy == SortBy.id) return;
            setState(() {
              _addUndoStep();
              _sortBy = SortBy.id;
              _scrollController.jumpTo(0.0);
            });
            _saveNavigation();
          },
        ),
        MenuItem(
          label: 'Score',
          icon: Icons.score,
          onSelected: () {
            if (_sortBy == SortBy.score) return;
            setState(() {
              _addUndoStep();
              _sortBy = SortBy.score;
              _scrollController.jumpTo(0.0);
            });
            _saveNavigation();
          },
        ),
      ],
      position: details.globalPosition,
      padding: const EdgeInsets.all(8.0),
    ).show(context);
  }

  Future<AlignmentSettings?> _pickNeedleSettings(BuildContext context) =>
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('EMBOSS Needle Settings'),
            content: IntrinsicHeight(
              child: AlignmentSettingsEditor(
                initialSettings: _settings,
              ),
            ),
          );
        },
      );

  void _showNeedleSettings(BuildContext context) async {
    final settings = await _pickNeedleSettings(context);
    if (settings == null || settings == _settings) return;
    if (!mounted) return;
    setState(() {
      _addUndoStep();
      _settings = settings;
    });
    _saveNavigation();
  }

  AlignmentViewHistory get _current => AlignmentViewHistory(
        inputA: [..._inputA],
        inputB: [..._inputB],
        direction: direction,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
        settings: _settings,
        scrollOffset:
            _scrollController.hasClients ? _scrollController.offset : 0.0,
      );

  void _addUndoStep() {
    if (!_isNavigationValid) return;
    _back.add(_current);
    _next.clear();
    if (_back.length > 100) {
      _back.removeAt(0);
    }
  }

  set _current(AlignmentViewHistory value) => _navigateToHistory(value);

  Future<void> onNavigateTo(
    List<String> a,
    List<String> b, {
    required AlignmentDirection direction,
    required SortBy sortBy,
    required SortOrder sortOrder,
  }) async {
    setState(() {
      this
        .._addUndoStep()
        .._direction = direction
        .._inputA = a
        .._inputB = b
        .._sortBy = sortBy
        .._sortOrder = sortOrder
        .._childOverride = null
        .._scrollController.jumpTo(0.0);
    });
    _saveNavigation();
  }

  void _navigateToHistory(AlignmentViewHistory last) {
    _inputA = last.inputA;
    _inputB = last.inputB;
    _direction = last.direction;
    _sortBy = last.sortBy;
    _sortOrder = last.sortOrder;
    _settings = last.settings;
    _childOverride = null;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(last.scrollOffset);
    }
  }

  void _navigateBack() {
    if (_back.isEmpty) return;
    setState(() {
      _next.add(_current);
      _current = _back.removeLast();
    });
  }

  void _navigateNext() {
    if (_next.isEmpty) return;
    setState(() {
      _back.add(_current);
      _current = _next.removeLast();
    });
  }

  Future<void> _loadNavigation() async {
    try {
      final v = await _storage.read(key: _kAlignmentPageState);
      if (v == null) return;
      final save = AlignmentViewSave.fromJson(jsonDecode(v));
      setState(() {
        _current = save.current;
        _back = save.back;
        _next = save.next;
      });
    } catch (e) {
      print('Error loading alignment view state: $e');
      return;
    }
  }

  Future<void> _doSaveNavigation() async {
    try {
      await _storage.write(
        key: _kAlignmentPageState,
        value: jsonEncode(AlignmentViewSave(
          current: _current,
          back: _back,
          next: _next,
        )),
      );
    } catch (e) {
      print('Error saving alignment view state: $e');
      return;
    }
  }

  bool get _isNavigationValid {
    return _inputA.isNotEmpty && _inputB.isNotEmpty;
  }

  void _saveNavigation() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 1), _doSaveNavigation);
  }

  void _onSelectInputA(BuildContext context) async {
    final String? r = await _pickSeq(context);
    if (r == null) return;
    if (!context.mounted) return;
    if (_inputA.firstOrNull == r) return;
    setState(() {
      _addUndoStep();
      _inputA = [r];
    });
    _saveNavigation();
  }

  void _onSelectInputB(BuildContext context) async {
    final String? r = await _pickSeq(context);
    if (r == null) return;
    if (!context.mounted) return;
    if (_inputB.firstOrNull == r) return;
    setState(() {
      _addUndoStep();
      _inputB = [r];
    });
    _saveNavigation();
  }

  void _onKeyEvent(BuildContext context, KeyEvent e) async {
    if (e.logicalKey == LogicalKeyboardKey.altLeft ||
        e.logicalKey == LogicalKeyboardKey.altRight) {
      _isAltHeld = e is KeyDownEvent || e is KeyRepeatEvent;
      return;
    }
    if (_isAltHeld) {
      if (e is KeyDownEvent &&
          (e.logicalKey == LogicalKeyboardKey.arrowLeft ||
              e.logicalKey == LogicalKeyboardKey.arrowRight)) {
        if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
          _navigateNext();
        } else {
          _navigateBack();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final inputALength = ref
        .watch(sequenceDatabaseNotifierProvider.select(
            (db) => _inputA.map((id) => db.resolve(id.substring(1))).toList()))
        .expand((e) => e)
        .toList()
        .length;
    final inputBLength = ref
        .watch(sequenceDatabaseNotifierProvider.select(
            (db) => _inputB.map((id) => db.resolve(id.substring(1))).toList()))
        .expand((e) => e)
        .toList()
        .length;
    final numResults = ref
        .watch(alignmentNumResultsProvider(
          _inputA,
          _inputB,
          direction: direction,
          sortBy: _sortBy,
          sortOrder: _sortOrder,
          settings: _settings,
        ))
        .when(
          data: (value) => value,
          error: (error, stackTrace) => null,
          loading: () => null,
        );
    return KeyboardListener(
      focusNode: _keyboardFocusNode,
      onKeyEvent: (e) => _onKeyEvent(context, e),
      child: MouseRegion(
        opaque: false,
        hitTestBehavior: HitTestBehavior.translucent,
        onEnter: (details) => _keyboardFocusNode.requestFocus(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Tooltip(
                      message: 'Back  (${altKey(Theme.of(context))}+🡄)',
                      child: Material(
                        color: Theme.of(context).cardColor,
                        child: InkWell(
                          onTap: _back.isNotEmpty ? _navigateBack : null,
                          child: AspectRatio(
                            aspectRatio: 1.0,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.navigate_before,
                                color: _back.isNotEmpty
                                    ? Colors.white
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Tooltip(
                      message: 'Next  (${altKey(Theme.of(context))}+🡆)',
                      child: Material(
                        color: Theme.of(context).cardColor,
                        child: InkWell(
                          onTap: _next.isNotEmpty ? _navigateNext : null,
                          child: AspectRatio(
                            aspectRatio: 1.0,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.navigate_next,
                                color: _next.isNotEmpty
                                    ? Colors.white
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Material(
                        color: Theme.of(context).cardColor,
                        child: InkWell(
                          onTapUp: (details) {
                            ContextMenu(
                              entries: <ContextMenuEntry>[
                                MenuItem(
                                  label: 'Both',
                                  icon: Icons.compare_arrows,
                                  onSelected: () =>
                                      direction = AlignmentDirection.both,
                                ),
                                MenuItem(
                                  label: 'Forward',
                                  icon: Icons.arrow_forward,
                                  onSelected: () =>
                                      direction = AlignmentDirection.forward,
                                ),
                                MenuItem(
                                  label: 'Backward',
                                  icon: Icons.arrow_back,
                                  onSelected: () =>
                                      direction = AlignmentDirection.backward,
                                ),
                              ],
                              position: details.globalPosition,
                              padding: const EdgeInsets.all(8.0),
                            ).show(context);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Direction: ${_direction.toString()}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontFamily: kFont),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Material(
                        color: Theme.of(context).cardColor,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Tooltip(
                                message: 'Sort By (${_sortBy.toString()})',
                                child: InkWell(
                                  onTapUp: (details) =>
                                      _showSortMenu(context, details),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0, horizontal: 16.0),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          'Sort By',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontFamily: kFont,
                                                fontSize: 10.0,
                                                color:
                                                    Colors.white.withAlpha(128),
                                              ),
                                        ),
                                        Padding(
                                          padding:
                                              EdgeInsetsGeometry.only(left: 4),
                                          child: Text(
                                            _sortBy.toString(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                    fontFamily: kFont,
                                                    fontSize: 14.0),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Tooltip(
                              message: 'Sort Order (${_sortOrder.toString()})',
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _addUndoStep();
                                    _sortOrder =
                                        _sortOrder == SortOrder.ascending
                                            ? SortOrder.descending
                                            : SortOrder.ascending;
                                    _scrollController.jumpTo(0.0);
                                  });
                                  _saveNavigation();
                                },
                                child: AspectRatio(
                                  aspectRatio: 1.0,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Icon(
                                      _sortOrder == SortOrder.ascending
                                          ? Icons.arrow_upward
                                          : Icons.arrow_downward,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Material(
                        color: Theme.of(context).cardColor,
                        child: Tooltip(
                          message: 'Needle Settings',
                          child: InkWell(
                            onTap: () => _showNeedleSettings(context),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 16.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.settings),
                                  Padding(
                                    padding: EdgeInsetsGeometry.only(left: 8),
                                    child: Text(
                                      'Settings',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                              fontFamily: kFont,
                                              fontSize: 14.0),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Material(
                      color: Theme.of(context).cardColor,
                      child: InkWell(
                        onTap: () => _onSelectInputA(context),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    'Input A',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontFamily: kFont,
                                          fontSize: 10.0,
                                          color: Colors.white.withAlpha(128),
                                        ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: AnimatedOpacity(
                                      opacity: inputALength > 0 ? 0.8 : 0.0,
                                      duration:
                                          const Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                      child: Text(
                                        '($inputALength sequences)',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontFamily: kFont,
                                              fontSize: 9.0,
                                              color:
                                                  Colors.white.withAlpha(128),
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Text(
                                  _inputA.isNotEmpty
                                      ? _inputA
                                          .fold('', (p, c) => '$p$c\n')
                                          .trim()
                                      : 'Click here to select a first sequence',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontFamily: kFont),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Material(
                      color: Theme.of(context).cardColor,
                      child: InkWell(
                        onTap: () => _onSelectInputB(context),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    'Input B',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontFamily: kFont,
                                          fontSize: 10.0,
                                          color: Colors.white.withAlpha(128),
                                        ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: AnimatedOpacity(
                                      opacity: inputBLength > 0 ? 0.8 : 0.0,
                                      duration:
                                          const Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                      child: Text(
                                        '($inputBLength sequences)',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontFamily: kFont,
                                              fontSize: 9.0,
                                              color:
                                                  Colors.white.withAlpha(128),
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Text(
                                  _inputB.isNotEmpty
                                      ? _inputB
                                          .fold('', (p, c) => '$p$c\n')
                                          .trim()
                                      : 'Click here to select a second sequence',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontFamily: kFont),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_childOverride != null) _childOverride!,
            if (_childOverride == null) ...[
              Expanded(
                child: AlignmentAnalysis(
                  inputA: _inputA,
                  inputB: _inputB,
                  direction: direction,
                  sortBy: _sortBy,
                  sortOrder: _sortOrder,
                  settings: _settings,
                  scrollController: _scrollController,
                  textSize: widget.textSize,
                  onTap: onNavigateTo,
                  onHoverStart: (result) => setState(() {
                    _hoverIds
                      ..clear()
                      ..add(result.second.id);
                    _hoverResult = result;
                  }),
                  onHoverEnd: (result) => setState(() {
                    _hoverIds.remove(result.second.id);
                    if (_hoverResult == result) _hoverResult = null;
                  }),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(4.0),
                child: Container(
                  color: Theme.of(context).cardColor,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 4.0, horizontal: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                  child: Text(
                                      '${_hoverIds.fold('', (p, c) => '$p>$c ').trim()} ',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontFamily: kFont,
                                            fontSize: 10.0,
                                            color: Colors.white.withAlpha(128),
                                          ))),
                              if (_hoverResult != null)
                                Text(
                                    'Score: ${_hoverResult!.analysis.score.toStringAsFixed(1)}'
                                    ', Identity: ${_hoverResult!.analysis.identity}/${_hoverResult!.analysis.a.data.length}'
                                    ' (${(100 * _hoverResult!.analysis.identity / _hoverResult!.analysis.a.data.length.toDouble()).toStringAsFixed(1)}%)'
                                    ', Similarity: ${_hoverResult!.analysis.similarity}/${_hoverResult!.analysis.a.data.length}'
                                    ' (${(100 * _hoverResult!.analysis.similarity / _hoverResult!.analysis.a.data.length.toDouble()).toStringAsFixed(1)}%)',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontFamily: kFont,
                                          fontSize: 10.0,
                                          color: Colors.white.withAlpha(128),
                                        )),
                              SizedBox(width: 64),
                            ],
                          ),
                        ),
                        Visibility(
                          visible: numResults != null,
                          child: Text(
                            '$numResults results',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontFamily: kFont,
                                  fontSize: 10.0,
                                  color: Colors.white.withAlpha(128),
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
