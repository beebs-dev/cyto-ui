import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_context_menu/flutter_context_menu.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/alignment_view.dart';
import 'package:oligotool/api.dart';
import 'package:oligotool/bioutil.dart';
import 'package:oligotool/linking_pcr_rename_oligo.dart';
import 'package:oligotool/linking_pcr_state.dart';
import 'package:oligotool/sequence_database.dart';
import 'package:oligotool/util.dart';
import 'package:toastification/toastification.dart';

class ThermoResult {
  final double tm;
  final double dg;

  ThermoResult({required this.tm, required this.dg});

  @override
  String toString() {
    return 'ThermoResult(tm: $tm, dg: $dg)';
  }
}

class LinkingPCRInput {
  final String? templateId;
  final String? outputPath;

  LinkingPCRInput({
    this.templateId,
    this.outputPath,
  });
}

class LinkingPCRPage extends ConsumerStatefulWidget {
  final LinkingPCRInput? initialInput;

  const LinkingPCRPage({super.key, this.initialInput});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _LinkingPCRPageState();
}

typedef ThermoAnalysis = Map<String, Map<String, ThermoResult>>;

class OligoLayout {
  final List<LinkingOligo> oligos;
  final List<int> spaceIndents;
  final List<String> dummies;

  const OligoLayout({
    required this.oligos,
    required this.spaceIndents,
    this.dummies = const [],
  });

  OligoLayout copyWith({
    List<LinkingOligo>? oligos,
    List<int>? spaceIndents,
    List<String>? dummies,
  }) {
    return OligoLayout(
      oligos: oligos ?? this.oligos,
      spaceIndents: spaceIndents ?? this.spaceIndents,
      dummies: dummies ?? this.dummies,
    );
  }
}

class _LinkingPCRPageState extends ConsumerState<LinkingPCRPage> {
  final _hScrollController = ScrollController();
  late TextEditingController _maxDeltaGController;
  late TextEditingController _maxOligoLengthController;

  String? _maxDeltaGError;
  String? _maxOligoLengthError;

  bool _autoGenerate = true;
  Offset? _dragStart;
  LinkingOligo? _dragOligo;
  LinkingOligo? _infoOligo;
  //int? _originalStart;
  //int? _originalLength;
  bool _resizing = false;
  MouseCursor? _cursorOverride;
  final _keyboardFocusNode = FocusNode();
  bool _isCtrlHeld = false;
  bool _isShiftHeld = false;
  bool _isHelpHeld = false;

  @override
  void initState() {
    super.initState();
    _maxDeltaGController = TextEditingController(
      text: ref
              .read(editorStateNotifierProvider)
              .maxDeltaG
              ?.toStringAsPrecision(3) ??
          '',
    );
    _maxOligoLengthController = TextEditingController(
      text: ref.read(editorStateNotifierProvider).maxOligoLength?.toString() ??
          '',
    );
    _maxDeltaGController.addListener(_onMaxDeltaGChanged);
    _maxOligoLengthController.addListener(_onMaxOligoLengthChanged);
  }

  @override
  void dispose() {
    _hScrollController.dispose();
    _maxDeltaGController
      ..removeListener(_onMaxDeltaGChanged)
      ..dispose();
    _maxOligoLengthController
      ..removeListener(_onMaxOligoLengthChanged)
      ..dispose();
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  void _onMaxDeltaGChanged() {
    final text = _maxDeltaGController.text;
    if (text.isEmpty) {
      ref.read(editorStateNotifierProvider.notifier).maxDeltaG = null;
      if (_maxDeltaGError != null) {
        setState(() => _maxDeltaGError = null);
      }
      return;
    }
    try {
      final value = double.parse(text);
      ref.read(editorStateNotifierProvider.notifier).maxDeltaG = value;
      setState(() => _maxDeltaGError = null);
    } catch (_) {
      setState(() => _maxDeltaGError = 'Invalid value');
    }
  }

  void _onMaxOligoLengthChanged() {
    final text = _maxOligoLengthController.text;
    if (text.isEmpty) {
      ref.read(editorStateNotifierProvider.notifier).maxOligoLength = null;
      if (_maxOligoLengthError != null) {
        setState(() => _maxOligoLengthError = null);
      }
      return;
    }
    try {
      final value = int.parse(text);
      ref.read(editorStateNotifierProvider.notifier).maxOligoLength = value;
      setState(() => _maxOligoLengthError = null);
    } catch (_) {
      setState(() => _maxOligoLengthError = 'Invalid value');
    }
  }

  bool _coveredByOligos(int index) {
    final viewOligos = ref.watch(viewOligosNotifierProvider);
    for (final oligo in viewOligos) {
      if (oligo.start <= index && oligo.end >= index) {
        return true;
      }
    }
    return false;
  }

  Widget _buildHeaderButton(
    BuildContext context, {
    required void Function() onTap,
    required IconData icon,
    required String text,
    bool disabled = false,
  }) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
        child: Material(
          color: Theme.of(context).cardColor,
          child: InkWell(
            onTap: disabled ? null : onTap,
            child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Icon(
                      icon,
                      color: disabled
                          ? Theme.of(context).disabledColor
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                    const SizedBox(width: 8.0),
                    Text(
                      text,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontFamily: kFont,
                            color: disabled
                                ? Theme.of(context).disabledColor
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                  ],
                )),
          ),
        ),
      );

  List<Widget> _buildHeader(BuildContext context) {
    final (
      templateId,
      workingPath,
      hasUndos,
      hasRedos,
    ) = ref.watch(editorStateNotifierProvider.select((editorState) => (
          editorState.templateId,
          editorState.workingPath,
          editorState.undos.isNotEmpty,
          editorState.redos.isNotEmpty,
        )));
    return [
      IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: IntrinsicHeight(
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: Tooltip(
                    message: 'Undo  (${ctrlKey(Theme.of(context))}+Z)',
                    child: Material(
                      color: Theme.of(context).cardColor,
                      child: InkWell(
                        onTap: hasUndos ? () => undo(context) : null,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Icon(
                            Icons.undo,
                            color: hasUndos
                                ? Theme.of(context).colorScheme.onSurface
                                : Theme.of(context).disabledColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: IntrinsicHeight(
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: Tooltip(
                    message: 'Redo  (${ctrlKey(Theme.of(context))}+Shift+Z)',
                    child: Material(
                      color: Theme.of(context).cardColor,
                      child: InkWell(
                        onTap: hasRedos ? () => redo(context) : null,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Icon(
                            Icons.redo,
                            color: hasRedos
                                ? Theme.of(context).colorScheme.onSurface
                                : Theme.of(context).disabledColor,
                          ),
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
                    onTap: () {},
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Template',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontFamily: kFont,
                                  fontSize: 10.0,
                                  color: Colors.white.withAlpha(128),
                                ),
                          ),
                          Text(
                            templateId != null
                                ? '>$templateId'
                                : '(Click to Select)',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontFamily: kFont,
                                  color: templateId == null
                                      ? Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withAlpha(128)
                                      : Theme.of(context).colorScheme.onSurface,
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
                    onTap: () {},
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Working Path',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontFamily: kFont,
                                  fontSize: 10.0,
                                  color: Colors.white.withAlpha(128),
                                ),
                          ),
                          Text(
                            workingPath != null
                                ? (workingPath.endsWith('/')
                                    ? '>$workingPath'
                                    : '>$workingPath/')
                                : '(Click to Select)',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontFamily: kFont,
                                  color: workingPath == null
                                      ? Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withAlpha(128)
                                      : Theme.of(context).colorScheme.onSurface,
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
      ),
      IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                child: Material(
                  color: Theme.of(context).cardColor,
                  child: InkWell(
                    onTap: () {},
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextField(
                        decoration: InputDecoration(
                          labelText: 'Max ΔG (kcal/mol)',
                          labelStyle: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                fontFamily: kFont,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                          border: OutlineInputBorder(),
                          hintText:
                              'Ensures sticky ends are appropriately sticky',
                          // remove the padding
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                            vertical: 4.0,
                          ),
                          // remove the border
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withAlpha(128),
                            ),
                          ),
                        ),
                        controller: _maxDeltaGController,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9]|-|\.')),
                        ],
                        keyboardType: TextInputType.number,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontFamily: kFont,
                              color: workingPath == null
                                  ? Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withAlpha(128)
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                child: Material(
                  color: Theme.of(context).cardColor,
                  child: InkWell(
                    onTap: () {},
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextField(
                        decoration: InputDecoration(
                          labelText: 'Max Length (bp)',
                          labelStyle: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                fontFamily: kFont,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                          border: OutlineInputBorder(),
                          hintText:
                              'Oligos at or below 60 bp tend to be cost effective.',
                          // remove the padding
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                            vertical: 4.0,
                          ),
                          // remove the border
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withAlpha(128),
                            ),
                          ),
                        ),
                        controller: _maxOligoLengthController,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        keyboardType: TextInputType.number,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontFamily: kFont,
                              color: workingPath == null
                                  ? Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withAlpha(128)
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _buildHeaderButton(
                context,
                icon: Icons.sync,
                text: 'Generate',
                disabled: _autoGenerate,
                onTap: () {},
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                child: Material(
                  color: Theme.of(context).cardColor,
                  child: InkWell(
                    onTap: () => setState(() => _autoGenerate = !_autoGenerate),
                    child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Stack(
                              children: [
                                Icon(Icons.check_box_outline_blank),
                                AnimatedOpacity(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                  opacity: _autoGenerate ? 1.0 : 0.0,
                                  child: Icon(Icons.check_box),
                                ),
                              ],
                            ),
                            const SizedBox(width: 8.0),
                            Text(
                              'Auto-Generate',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontFamily: kFont,
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  ),
                            ),
                          ],
                        )),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _buildHeaderButton(
                context,
                icon: Icons.settings,
                text: 'Settings',
                onTap: () {},
              ),
            ),
          ],
        ),
      ),

      Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [],
      ),

      // TODO: integrate options for ThermoAnalysis
    ];
  }

  Future<void> deleteSelection(BuildContext context) async {
    if (_selectedOligos.isEmpty) return;
    final editorState = ref.read(editorStateNotifierProvider.notifier);
    await applyAction(
      context,
      MultiDeleteAction(
        values: _selectedOligos
            .map((id) => editorState.getOligo(ref, id))
            .nonNulls
            .toList(),
      ),
    );
  }

  void onSeqMoveStart({
    required BuildContext context,
    required LinkingOligo oligo,
    required DragStartDetails details,
    required int row,
    required Map<String, int> rows,
  }) =>
      setState(() {
        if (!_selectedOligos.contains(oligo.id)) {
          if (_selectionRange?.hasOverlap(oligo.range) == true) {
            // Move everything that's in the selection range.
            confirmSelection();
          } else {
            // Move only this one oligo under the cursor.
            _selectedOligos
              ..clear()
              ..add(oligo.id);
          }
        }
        _selectionRange = null;
        _originalSelectionRange = null;
        _dragStart = details.localPosition;
        _dragOligo = oligo;
        _infoOligo = oligo;
        final pendingOligoState =
            ref.read(pendingOligoStateNotifierProvider).clone();
        for (var id in _selectedOligos) {
          final o =
              ref.read(editorStateNotifierProvider.notifier).getOligo(ref, id)!;
          pendingOligoState.oligos.putIfAbsent(o.id, () => o);
          pendingOligoState.originalRows.putIfAbsent(o.id, () => rows[id] ?? 0);
          pendingOligoState.originalStarts.putIfAbsent(o.id, () => o.start);
        }
        ref
            .read(pendingOligoStateNotifierProvider.notifier)
            .updateAll(pendingOligoState);
        _cursorOverride = SystemMouseCursors.move;
      });

  void onSeqMoveUpdate({
    required BuildContext context,
    required LinkingOligo oligo, // ignore
    required DragUpdateDetails details,
  }) =>
      setState(() {
        _infoOligo = oligo;
        final delta = details.localPosition.dx - _dragStart!.dx;
        final count = (delta /
                textSize(
                    ' ',
                    Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontFamily: kFont,
                          fontSize: 14,
                        )).width)
            .round();
        final pendingOligoState =
            ref.read(pendingOligoStateNotifierProvider).clone();
        final viewOligos = ref.read(viewOligosNotifierProvider);
        final editorState = ref.read(editorStateNotifierProvider);
        _selectedOligos.map((id) {
          // Why does oligos have two 313's?
          final original = viewOligos.firstWhere((o) => o.id == id);
          final originalStart = pendingOligoState.originalStarts[id] ??
              editorState.getOligo(ref, id)!.start;
          final newStart = originalStart + count;
          // state.oligos won't have the right state until the network returns
          // we need to get it from pendingOligoStateNotifier
          return original.copyWith(
            start: newStart.clamp(0, seq.length - original.length),
          );
        }).forEach((o) => pendingOligoState.oligos[o.id] = o);
        ref
            .read(pendingOligoStateNotifierProvider.notifier)
            .updateAll(pendingOligoState);
      });

  Future<void> _commitPending(BuildContext context) async {
    final values = <MultiUpdateOligo>[];
    final pendingOligoState =
        ref.read(pendingOligoStateNotifierProvider).clone();
    final editorState = ref.read(editorStateNotifierProvider.notifier);
    for (var id in pendingOligoState.oligos.keys) {
      final pendingOligo = pendingOligoState.oligos[id]!;
      values.add(MultiUpdateOligo(
        value: pendingOligo,
        previous: editorState.getOligo(ref, id)!,
      ));
      // The original start becomes the new start.
      pendingOligoState.originalStarts[id] = pendingOligo.start;
    }
    ref
        .read(pendingOligoStateNotifierProvider.notifier)
        .updateAll(pendingOligoState);
    await applyAction(context, MultiUpdateOligoAction(values: values));
    // Race condition: a commit is in progress while keyboardMoveRepeat is called.
    // In this case, we don't want to clear the pending state.
    if (_keyboardMoving) return;
    ref.read(pendingOligoStateNotifierProvider.notifier).clear();
  }

  bool _keyboardMoving = false;

  void onSeqMoveEnd({
    required BuildContext context,
    required LinkingOligo oligo, // ignore
    required DragEndDetails details,
  }) async {
    setState(() {
      _dragStart = null;
      _dragOligo = null;
      _cursorOverride = null;
    });
    await _commitPending(context);
  }

  void onResizeStart({
    required LinkingOligo oligo,
    required bool left,
    required DragStartDetails details,
    required int row,
    required Map<String, int> rows,
  }) {
    setState(() {
      if (!_selectedOligos.contains(oligo.id)) {
        _selectedOligos
          ..clear()
          ..add(oligo.id);
      }
      _selectionRange = null;
      _originalSelectionRange = null;
      _dragStart = details.localPosition;
      _dragOligo = oligo;
      _infoOligo = oligo;
      _cursorOverride =
          left ? SystemMouseCursors.resizeLeft : SystemMouseCursors.resizeRight;
      _resizing = true;
    });
    final pendingOligoState =
        ref.read(pendingOligoStateNotifierProvider).clone();
    for (var id in _selectedOligos) {
      final o =
          ref.read(editorStateNotifierProvider.notifier).getOligo(ref, id)!;
      pendingOligoState.oligos.putIfAbsent(o.id, () => o);
      pendingOligoState.originalRows.putIfAbsent(o.id, () => rows[id] ?? 0);
      pendingOligoState.originalStarts.putIfAbsent(o.id, () => o.start);
    }
    ref
        .read(pendingOligoStateNotifierProvider.notifier)
        .updateAll(pendingOligoState);
  }

  void onResizeUpdate({
    required BuildContext context,
    required LinkingOligo oligo,
    required bool left,
    required DragUpdateDetails details,
  }) {
    setState(() {
      _dragStart ??= details.localPosition;
      _resizing = true;
      _infoOligo = oligo;
    });
    final delta = details.localPosition.dx - _dragStart!.dx;
    final count = (delta /
            textSize(
                ' ',
                Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontFamily: kFont,
                      fontSize: 14,
                    )).width)
        .round();
    final pendingOligoState =
        ref.read(pendingOligoStateNotifierProvider).clone();
    final viewOligos = ref.read(viewOligosNotifierProvider);
    final editorState = ref.read(editorStateNotifierProvider);
    final stateOligos = editorState.getOligos(ref);
    _selectedOligos.map((id) {
      final original = viewOligos.firstWhere((o) => o.id == id);
      final originalStart = pendingOligoState.originalStarts[id] ??
          stateOligos.firstWhere((o) => o.id == id).start;
      final originalLength = pendingOligoState.originalLengths[id] ??
          stateOligos.firstWhere((o) => o.id == id).length;
      final newStart = originalStart + count;
      return left
          ? original.copyWith(
              start: newStart.clamp(0, seq.length - original.length),
              length: (originalLength - count).clamp(1, seq.length - newStart),
            )
          : original.copyWith(
              length: (originalLength + count)
                  .clamp(1, seq.length - original.start),
            );
    }).forEach((o) => pendingOligoState.oligos[o.id] = o);
    ref
        .read(pendingOligoStateNotifierProvider.notifier)
        .updateAll(pendingOligoState);
  }

  void onResizeEnd({
    required BuildContext context,
    required LinkingOligo oligo,
    required DragEndDetails details,
  }) async {
    setState(() {
      _dragStart = null;
      _dragOligo = null;
      _resizing = false;
      _cursorOverride = null;
    });
    await _commitPending(context);
  }

  Widget _buildColoredSequence(
    BuildContext context,
    LinkingOligo oligo, {
    required int spacePrefix,
    required int row,
    required Map<String, int> rows,
    String? error,
  }) {
    final selected = _selectedOligos.contains(oligo.id);
    return MouseRegion(
      // This is necessary so other MouseRegions can detect
      // through this widget tree.
      key: ValueKey('colored-seq-${oligo.id}-$row'),
      opaque: false,
      hitTestBehavior: HitTestBehavior.translucent,
      child: Row(
        children: [
          SizedBox(
            width: spacePrefix *
                textSize(
                    ' ',
                    Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontFamily: kFont,
                          fontSize: 14,
                        )).width,
          ),
          MouseRegion(
            opaque: false,
            hitTestBehavior: HitTestBehavior.translucent,
            onEnter: (_) =>
                setState(() => _cursorOverride = SystemMouseCursors.move),
            onExit: (_) {
              if (_dragOligo != null) return;
              setState(() => _cursorOverride = null);
            },
            child: _ColoredSeq(
              oligo: oligo,
              seq: seqForOligo(oligo),
              error: error,
              resizing: _dragOligo == oligo,
              selected: selected,
              noHover: _dragOligo != null && _dragOligo != oligo,
              numSelected: _selectedOligos.length,
              onSelected: () => setState(() {
                if (!_isShiftHeld) _selectedOligos.clear();
                _selectedOligos.add(oligo.id);
                _selectionRange = null;
                _originalSelectionRange = null;
              }),
              onFlipDirection: (BuildContext context) async {
                if (_selectedOligos.isEmpty) {
                  // Just flip this one, and select it.
                  setState(() {
                    _selectedOligos.clear();
                    _selectedOligos.add(oligo.id);
                  });
                  await applyAction(
                      context,
                      UpdateOligoAction(
                        value: oligo.copyWith(forward: !oligo.forward),
                        previous: oligo,
                      ));
                  return;
                }
                await flipSelection(context);
              },
              onCopy: (BuildContext context, {bool complement = false}) async {
                if (_selectedOligos.isEmpty) {
                  // Just copy the one under the mouse.
                  final fasta = Sequence(
                    id: oligo.id,
                    data: seqForOligo(oligo),
                    timestamp: DateTime.now(),
                  ).fasta;
                  await Clipboard.setData(ClipboardData(text: fasta));
                  if (!context.mounted) return;
                  toastification.show(
                    context: context,
                    title: Text("Copied '${oligo.id}' to clipboard"),
                    autoCloseDuration: const Duration(seconds: 2),
                  );
                  return;
                }
                copySelection(context, complement: complement);
              },
              onRename: (BuildContext context) async {
                final String? newId = await showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: Text('Rename Oligo'),
                      contentPadding: const EdgeInsets.all(0.0),
                      content: RenameOligoDialog(path: oligo.id),
                    );
                  },
                );
                if (newId == null || newId == oligo.id) return;
                if (!context.mounted) return;
                await applyAction(
                    context,
                    MultiAction(actions: [
                      DeleteAction(value: oligo),
                      UpdateOligoAction(
                        value: oligo.copyWith(id: newId),
                        previous: null,
                      ),
                    ]));
              },
              onDelete: (BuildContext context) async {
                await deleteSelection(context);
              },
              onMouseEnter: (BuildContext context) => setState(() {
                _highlightOligos.add(oligo.id);
                _infoOligo = oligo;
              }),
              onMouseExit: (BuildContext context) => setState(() {
                _highlightOligos.remove(oligo.id);
                _infoOligo = null;
              }),
              isBaseSelected: (index, base) {
                final realIndex = index + oligo.start;
                return _selectionRange?.contains(realIndex + 1) ?? false;
              },
              isBaseHighlighted: (index, base) {
                final realIndex = index + oligo.start;
                return _cursorPosition.contains(realIndex + 1) ||
                    (_selectionRange?.contains(realIndex + 1) ?? false);
              },
              onMoveStart: ({
                required BuildContext context,
                required LinkingOligo oligo,
                required DragStartDetails details,
              }) =>
                  onSeqMoveStart(
                context: context,
                oligo: oligo,
                details: details,
                row: row,
                rows: rows,
              ),
              onMoveUpdate: onSeqMoveUpdate,
              onMoveEnd: onSeqMoveEnd,
              onResizeStart: ({
                required BuildContext context,
                required LinkingOligo oligo,
                required bool left,
                required DragStartDetails details,
              }) =>
                  onResizeStart(
                oligo: oligo,
                left: left,
                details: details,
                row: row,
                rows: rows,
              ),
              onResizeUpdate: onResizeUpdate,
              onResizeEnd: onResizeEnd,
            ),
          ),
        ],
      ),
    );
  }

  void copySelection(BuildContext context, {bool complement = false}) async {
    if (_selectionRange != null) {
      await Clipboard.setData(ClipboardData(
          text: _seqForOligoRaw(
              _selectionRange!.start - 1, _selectionRange!.length, true)));
      if (!context.mounted) return;
      toastification.show(
        context: context,
        title: Text("Copied selection to clipboard"),
        autoCloseDuration: const Duration(seconds: 2),
      );
      return;
    }
    if (_selectedOligos.isEmpty) return;
    final editorState = ref.read(editorStateNotifierProvider);
    final stateOligos = editorState.getOligos(ref);
    var it = (_selectedOligos.toList()..sort((a, b) => a.compareTo(b)))
        .map((id) => stateOligos.firstWhere((o) => o.id == id))
        .map((oligo) => Sequence(
              id: oligo.id,
              data: seqForOligo(oligo),
              timestamp: DateTime.now(),
            ));
    if (complement) {
      it = it.map((seq) => seq.complement);
    }
    final fasta = it.map((seq) => seq.fasta).fold('', (p, c) => '$p$c\n\n');
    await Clipboard.setData(ClipboardData(text: fasta));
    if (!context.mounted) return;
    toastification.show(
      context: context,
      title: Text(_selectedOligos.length == 1
          ? "Copied '${_selectedOligos.first}' to clipboard"
          : "Copied ${_selectedOligos.length} sequences to clipboard"),
      autoCloseDuration: const Duration(seconds: 2),
    );
  }

  String _seqForOligoRaw(int start, int length, bool forwards) {
    final sub = seq.substring(
        start.clamp(0, seq.length), (start + length).clamp(0, seq.length));
    if (!forwards) {
      return sub.split('').map((base) {
        switch (base) {
          case 'A':
            return 'T';
          case 'T':
            return 'A';
          case 'C':
            return 'G';
          case 'G':
            return 'C';
          default:
            return base; // Should not happen
        }
      }).join();
    }
    return sub;
  }

  String seqForOligo(LinkingOligo oligo) {
    return _seqForOligoRaw(
      oligo.start,
      oligo.length,
      oligo.forward,
    );
  }

  Widget _buildTemplateBase(
    BuildContext context,
    String base,
    bool highlighted,
    bool selected,
  ) =>
      Container(
        decoration: BoxDecoration(
          color: highlighted
              ? (selected ? Colors.amber : Colors.white.withAlpha(255))
              : selected
                  ? Colors.white.withAlpha(255)
                  : Colors.transparent,
        ),
        child: _buildBase(context, base),
      );

  final Set<String> _selectedOligos = <String>{};
  final Set<int> _cursorPosition = <int>{};
  Range? _selectionRange;
  Range? _originalSelectionRange;
  int? _selectStartIndex;
  int? _selectEndIndex;

  List<Widget> _buildTickLinesInner(BuildContext context) {
    final chars = seq.split('');
    final result = <Widget>[];
    final viewOligos = ref.watch(viewOligosNotifierProvider);
    for (var i = 0; i < chars.length; i += 1) {
      final index = i + 1;
      final selected = _selectionRange?.contains(index) == true;
      bool isSticky = false;
      bool oneOverlapFound = false;
      for (var oligo in viewOligos) {
        if (oligo.contains(index - 1)) {
          if (oneOverlapFound) {
            isSticky = true;
            break;
          }
          oneOverlapFound = true;
        }
      }
      result.add(LineTick(
        index: index,
        visible: i == 0 || index % 10 == 0,
        error: !_coveredByOligos(index),
        sticky: isSticky,
        selected: selected,
        hovering: selected,
        onMouseEnter: () => setState(() {
          _cursorPosition.add(index);
          _selectEndIndex = index;
        }),
        onMouseExit: () => setState(() {
          _cursorPosition.remove(index);
        }),
        onMouseUpdate: (details) {},
        onDragStart: (details) => setState(() {
          if (!_isShiftHeld) {
            // The selection is not additive.
            _originalSelectionRange = null;
          }
          _selectStartIndex = index;
          _dragStart ??= details.localPosition;
          _selectedOligos.clear();
        }),
        onDragUpdate: (details) => setState(() {
          _dragStart ??= details.localPosition;
          final delta = details.localPosition.dx - _dragStart!.dx;
          final count = (delta /
                  textSize(
                      ' ',
                      Theme.of(context).textTheme.bodyMedium!.copyWith(
                            fontFamily: kFont,
                            fontSize: 14,
                          )).width)
              .round();
          int start = count < 0 ? index + count : index;
          int end = count < 0 ? index : index + count;
          final originalSelectionRange = _originalSelectionRange;
          if (_isShiftHeld && originalSelectionRange != null) {
            start = min(start, originalSelectionRange.start);
            end = max(end, originalSelectionRange.end);
          }
          start = start.clamp(0, seq.length);
          end = end.clamp(0, seq.length);
          _selectionRange = Range(start: start, end: end);
          _selectionRange = _cursorPosition.fold(
              _selectionRange!, (p, c) => p!.growToInclude(c));
        }),
        onDragEnd: (details) => setState(() {
          int start = _selectStartIndex!;
          int end = _selectEndIndex!;
          if (start > end) {
            // Swap start and end if start is greater than end
            final temp = start;
            start = end;
            end = temp;
          }
          final originalSelectionRange = _originalSelectionRange;
          if (_isShiftHeld && originalSelectionRange != null) {
            start = min(start, originalSelectionRange.start);
            end = max(end, originalSelectionRange.end);
          }
          start = start.clamp(0, seq.length);
          end = end.clamp(0, seq.length);
          _selectionRange = Range(start: start, end: end);
          _originalSelectionRange = _selectionRange;
          _selectStartIndex = null;
          _dragStart = null;
        }),
      ));
    }
    return result;
  }

  String? _oligoError(LinkingOligo oligo) {
    final maxSeqLength = int.tryParse(_maxOligoLengthController.text);
    if (maxSeqLength != null) {
      if (oligo.length > maxSeqLength) {
        return 'Maximum length exceeded';
      }
    }
    return null;
  }

  Widget _buildOligoHeader(
    BuildContext context, {
    required LinkingOligo oligo,
    required int j,
    required List<int> spaceIndents,
    required String? error,
    required Color backgroundColor,
  }) {
    return SizedBox(
      height: 16,
      child: Row(
        children: [
          SizedBox(
            width: (1.5 + spaceIndents[j]) *
                textSize(
                    ' ',
                    Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontFamily: kFont,
                          fontSize: 14,
                        )).width,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomLeft,
                colors: [
                  Colors.transparent,
                  backgroundColor,
                  backgroundColor,
                  Colors.transparent,
                ],
              ),
            ),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              opacity: _highlightOligos.contains(oligo.id) ? 1.0 : 0.35,
              child: Row(
                children: [
                  Text(
                    oligo.id,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFamily: kFont,
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 10.0,
                        ),
                  ),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    opacity: error != null ? 1.0 : 0.0,
                    child: Row(
                      children: [
                        const SizedBox(width: 8.0),
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.red,
                          size: 14.0,
                        ),
                        const SizedBox(width: 4.0),
                        Text(
                          error ?? '',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontFamily: kFont,
                                    color: Colors.red,
                                    fontSize: 10.0,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildOligosInner(
    BuildContext context, {
    required List<OligoLayout> layout,
    bool forwards = true,
  }) {
    final rows = <String, int>{};
    for (var i = 0; i < layout.length; i += 1) {
      final row = layout[i];
      for (var oligo in row.oligos) {
        rows[oligo.id] = i;
      }
    }
    //final editorState = ref.read(editorStateNotifierProvider);
    return [
      // Are the onPanUpdate and onPanEnd cancelled because the parent tree is removed?
      // Try preserving the parent tree until we're done moving <3
      // No, because it happens even when the number of rows doesn't change.
      // It seems to be because the tree was changed at all.
      // Try to ensure a dummy object is left in the tree with the same handlers and key
      // until the end of the drag.
      ...layout.asMap().map((i, row) {
        // Don't forget to create the dummy :)
        var oligos = row.oligos;
        var spaceIndents = row.spaceIndents;
        final dummies = row.dummies
            .where((dummy) => !oligos.any((oligo) => oligo.id == dummy))
            .toList();
        if (dummies.isNotEmpty) {
          final dummyOligos = dummies
              .map((id) =>
                  ref.watch(sequenceDatabaseNotifierProvider.select((db) {
                    final seq = db.getSequence(id);
                    if (seq == null) return null;
                    return decodeOligo(seq);
                  })))
              .nonNulls
              .toList();
          oligos = [
            ...oligos,
            ...dummyOligos,
          ];
          spaceIndents = [
            ...spaceIndents,
            ...dummyOligos.map((_) => 0),
          ];
        }
        return MapEntry(
            i,
            Row(
              key: ValueKey('row-$i'),
              children: [
                ...oligos.asMap().map((j, oligo) {
                  final error = _oligoError(oligo);
                  final backgroundColor = Theme.of(context)
                      .canvasColor
                      .withAlpha(
                          _highlightOligos.contains(oligo.id) ? 192 : 64);
                  final isDummy = j > row.oligos.length - dummies.length;
                  return MapEntry(
                    j,
                    Opacity(
                      key: ValueKey('inner-${oligo.id}'),
                      // The dummy MUST be in the widget tree for it to work.
                      opacity: isDummy ? 0.0 : 1.0,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildOligoHeader(
                              context,
                              oligo: oligo,
                              j: j,
                              spaceIndents: spaceIndents,
                              error: error,
                              backgroundColor: backgroundColor,
                            ),
                            _buildColoredSequence(
                              context,
                              oligo,
                              spacePrefix: spaceIndents[j],
                              row: i,
                              error: error,
                              rows: rows,
                            ),
                          ]),
                    ),
                  );
                }).values,
              ],
            ));
      }).values,
    ];
  }

  Future<void> flipSelection(BuildContext context) async {
    final db = ref.read(sequenceDatabaseNotifierProvider);
    await applyAction(
        context,
        MultiUpdateOligoAction(
            values: _selectedOligos.map((id) {
          final value = decodeOligo(db.getSequence(id)!)!;
          return MultiUpdateOligo(
            value: value.copyWith(forward: !value.forward),
            previous: value,
          );
        }).toList()));
  }

  MenuItem _newPrimerMenuItem(
    BuildContext context, {
    required int start,
    required bool forward,
  }) {
    return MenuItem(
      label: 'New Primer (${forward ? 'Forward' : 'Reverse'})',
      icon: Icons.add,
      onSelected: () async {
        final viewOligos = ref.read(viewOligosNotifierProvider);
        final workingPath = ref.read(editorStateNotifierProvider).workingPath;
        if (_selectionRange != null) {
          await applyAction(
              context,
              UpdateOligoAction(
                value: LinkingOligo(
                  id: '$workingPath/NewOligo-${viewOligos.length + 1}',
                  forward: forward,
                  start: _selectionRange!.start - 1,
                  length: _selectionRange!.length,
                ),
                previous: null,
              ));
          setState(() {
            _selectionRange = null;
            _originalSelectionRange = null;
          });
          return;
        }
        await applyAction(
            context,
            UpdateOligoAction(
              value: LinkingOligo(
                id: '$workingPath/NewOligo-${viewOligos.length + 1}',
                forward: forward,
                start: start,
                length: 22,
              ),
              previous: null,
            ));
      },
    );
  }

  Future<void> showMarginContextMenu(
    BuildContext context, {
    required Offset position,
    required bool forward,
  }) async {
    final start = ((_hScrollController.offset + position.dx) /
                textSize(
                    ' ',
                    Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontFamily: kFont,
                          fontSize: 14,
                        )).width)
            .round() -
        12;
    if (_selectionRange?.contains(start) == false) {
      // Deselect the current selection if it does not contain the start position.
      setState(() {
        _selectionRange = null;
        _originalSelectionRange = null;
      });
    }
    ContextMenu(
      entries: <ContextMenuEntry>[
        _newPrimerMenuItem(context, start: start, forward: true),
        _newPrimerMenuItem(context, start: start, forward: false),
        //MenuItem(
        //  label: 'New Primer (${forward ? 'Forward' : 'Reverse'})',
        //  icon: Icons.add,
        //  onSelected: () async {
        //    final viewOligos = ref.read(viewOligosNotifierProvider);
        //    final workingPath =
        //        ref.read(editorStateNotifierProvider).workingPath;
        //    if (_selectionRange != null) {
        //      await applyAction(
        //          context,
        //          UpdateOligoAction(
        //            value: LinkingOligo(
        //              id: '$workingPath/NewOligo-${viewOligos.length + 1}',
        //              forward: forward,
        //              start: _selectionRange!.start - 1,
        //              length: _selectionRange!.length,
        //            ),
        //            previous: null,
        //          ));
        //      setState(() {
        //        _selectionRange = null;
        //        _originalSelectionRange = null;
        //      });
        //      return;
        //    }
        //    await applyAction(
        //        context,
        //        UpdateOligoAction(
        //          value: LinkingOligo(
        //            id: 'NewOligo-${viewOligos.length + 1}',
        //            forward: forward,
        //            start: start,
        //            length: 22,
        //          ),
        //          previous: null,
        //        ));
        //  },
        //),
        if (_selectedOligos.isNotEmpty)
          MenuHeader(text: '${_selectedOligos.length} selected'),
        if (_selectedOligos.isNotEmpty)
          MenuItem(
            label: 'Flip Direction',
            icon: Icons.vertical_align_center,
            onSelected: () async => await flipSelection(context),
          ),
        if (_selectionRange != null || _selectedOligos.isNotEmpty) ...[
          const MenuDivider(),
          MenuItem(
            label: _selectionRange != null ? 'Copy Slice' : 'Copy',
            icon: Icons.copy,
            onSelected: () async {
              copySelection(context);
            },
          ),
          MenuItem(
            label: 'Copy Complement',
            icon: Icons.copy_rounded,
            onSelected: () async {
              if (_selectionRange != null) {
                await Clipboard.setData(ClipboardData(
                    text: _seqForOligoRaw(
                  _selectionRange!.start - 1,
                  _selectionRange!.length,
                  false,
                )));
                if (!context.mounted) return;
                toastification.show(
                  context: context,
                  title: Text("Copied selection complement to clipboard"),
                  autoCloseDuration: const Duration(seconds: 2),
                );
                return;
              }
              copySelection(context, complement: true); // TODO: complementary
            },
          ),
        ],
      ],
      position: position,
      padding: const EdgeInsets.all(8.0),
    ).show(context);
  }

  Set<String> _highlightOligos = <String>{};

  Widget _buildTemplateSeq(BuildContext context) => MouseRegion(
        opaque: false,
        hitTestBehavior: HitTestBehavior.translucent,
        child: Container(
          color: Colors.black,
          child: Row(children: [
            Text(
              '5\'',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontFamily: kFont,
                    color: Colors.red.withAlpha(128),
                    fontSize: 14,
                  ),
            ),
            Text(
              '-',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontFamily: kFont,
                    color: Colors.white.withAlpha(128),
                    fontSize: 14,
                  ),
            ),
            ...seq
                .split('')
                .asMap()
                .map((i, base) => MapEntry(
                    i,
                    _buildTemplateBase(
                      context,
                      base,
                      _cursorPosition.contains(i + 1),
                      _selectionRange?.contains(i + 1) == true,
                    )))
                .values,
            Text(
              '-',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontFamily: kFont,
                    color: Colors.white.withAlpha(100),
                    fontSize: 14,
                  ),
            ),
            Text(
              '3\'',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontFamily: kFont,
                    color: Colors.red.withAlpha(100),
                    fontSize: 14,
                  ),
            ),
          ]),
        ),
      );

  Widget _buildOligos(
    BuildContext context, {
    required List<OligoLayout> layout,
    required bool forward,
    EdgeInsetsGeometry? padding,
  }) =>
      GestureDetector(
        behavior: HitTestBehavior.translucent,
        onSecondaryTapUp: (details) => showMarginContextMenu(
          context,
          position: details.globalPosition,
          forward: forward,
        ),
        child: Padding(
          padding: padding ?? const EdgeInsets.all(0.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _buildOligosInner(
              context,
              layout: layout,
              forwards: forward,
            )
                .map((o) => [
                      SizedBox(height: 4),
                      o,
                    ])
                .expand((e) => e)
                .toList(),
          ),
        ),
      );

  Widget _buildBackground(BuildContext context) => Opacity(
        opacity: 0.5,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onSecondaryTapUp: (details) => showMarginContextMenu(
            context,
            position: details.globalPosition,
            // This should always be forward=false because of how the layers
            // are arranged. The bottom margin is always an area for the reverse
            // oligos and it can't be included in the normal margin because the
            // vertical scroll area must have a minimal height.
            forward: false,
          ),
          child: MouseRegion(
            opaque: false,
            hitTestBehavior: HitTestBehavior.translucent,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 3 *
                      textSize(
                          ' ',
                          Theme.of(context).textTheme.bodyMedium!.copyWith(
                                fontFamily: kFont,
                                fontSize: 14,
                              )).width,
                ),
                ..._buildTickLinesInner(context),
              ],
            ),
          ),
        ),
      );

  Widget _buildSequenceDisplay(
    BuildContext context, {
    required List<OligoLayout> forwardLayout,
    required List<OligoLayout> backwardLayout,
  }) =>
      MouseRegion(
        opaque: false,
        child: SizedBox(
          width: (seq.length + 6) *
              textSize(
                  ' ',
                  Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontFamily: kFont,
                        fontSize: 14,
                      )).width,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Add a margin to account for the tick marks at the top of the edit area.
                _buildOligos(
                  context,
                  forward: true,
                  padding: EdgeInsets.only(top: 100, bottom: 4),
                  layout: forwardLayout,
                ),
                SizedBox(height: 16),
                _buildTemplateSeq(context),
                _buildOligos(
                  context,
                  forward: false,
                  padding: EdgeInsets.only(bottom: 100),
                  layout: backwardLayout,
                ),
              ],
            ),
          ),
        ),
      );

  Future<void> applyAction(BuildContext context, EditorAction action,
          {bool undoable = true}) =>
      ref
          .read(editorStateNotifierProvider.notifier)
          .apply(context, action, undoable: undoable);

  List<LinkingOligo> confirmSelection() {
    final affected = ref.read(viewOligosNotifierProvider).where((oligo) {
      return oligo.range.hasOverlap(_selectionRange!);
    }).toList();
    final newSelection = <String>{};
    for (var oligo in affected) {
      newSelection.add(oligo.id);
    }
    setState(() {
      _selectionRange = null;
      _originalSelectionRange = null;
      _selectedOligos.clear();
      _selectedOligos.addAll(newSelection);
    });
    return affected;
  }

  void _keyboardMoveStart(BuildContext context, int delta) {
    _keyboardMoving = true;
    final pendingOligoState =
        ref.read(pendingOligoStateNotifierProvider).clone();
    if (_selectionRange != null) {
      // Convert the range into a list of selected oligos.
      confirmSelection();
    }
    for (var id in _selectedOligos) {
      final o = pendingOligoState.oligos[id] ??
          ref.read(editorStateNotifierProvider.notifier).getOligo(ref, id)!;
      final newStart = o.start + delta;
      pendingOligoState.oligos[o.id] = o.copyWith(
        start: newStart.clamp(0, seq.length - o.length),
      );
      pendingOligoState.originalRows.putIfAbsent(o.id, () => 0);
      pendingOligoState.originalStarts.putIfAbsent(o.id, () => o.start);
    }
    ref
        .read(pendingOligoStateNotifierProvider.notifier)
        .updateAll(pendingOligoState);
  }

  Future<void> _keyboardMoveEnd(BuildContext context) async {
    _keyboardMoving = false;
    await _commitPending(context);
  }

  void _keyboardMoveRepeat(BuildContext context, int delta) {
    _keyboardMoving = true;
    final pendingOligoState =
        ref.read(pendingOligoStateNotifierProvider).clone();
    for (var id in _selectedOligos) {
      final o = pendingOligoState.oligos.containsKey(id)
          ? pendingOligoState.oligos[id]!
          : ref.read(editorStateNotifierProvider.notifier).getOligo(ref, id)!;
      final newStart = o.start + delta;
      pendingOligoState.oligos[id] = o.copyWith(
        start: newStart.clamp(0, seq.length - o.length),
      );
      pendingOligoState.originalRows.putIfAbsent(o.id, () => 0);
      pendingOligoState.originalStarts.putIfAbsent(o.id, () => o.start);
    }
    ref
        .read(pendingOligoStateNotifierProvider.notifier)
        .updateAll(pendingOligoState);
  }

  Future<void> undo(BuildContext context) async {
    print('undo()');
    await ref.read(editorStateNotifierProvider.notifier).undo(context);
  }

  Future<void> redo(BuildContext context) async {
    print('redo()');
    await ref.read(editorStateNotifierProvider.notifier).redo(context);
  }

  void _onKeyEvent(BuildContext context, KeyEvent e) async {
    try {
      if ((e.logicalKey == LogicalKeyboardKey.backspace ||
              e.logicalKey == LogicalKeyboardKey.delete) &&
          e is KeyDownEvent) {
        await deleteSelection(context);
        return;
      }
      if (e.logicalKey == LogicalKeyboardKey.keyC &&
          e is KeyDownEvent &&
          _isCtrlHeld) {
        copySelection(context);
        return;
      }
      if (e.logicalKey == LogicalKeyboardKey.enter && e is KeyDownEvent) {
        confirmSelection();
        return;
      }
      if (e.logicalKey == LogicalKeyboardKey.slash ||
          e.logicalKey == LogicalKeyboardKey.f1) {
        setState(() => _isHelpHeld = e is KeyDownEvent || e is KeyRepeatEvent);
        return;
      }
      if (e.logicalKey == LogicalKeyboardKey.shiftLeft ||
          e.logicalKey == LogicalKeyboardKey.shiftRight) {
        _isShiftHeld = e is KeyDownEvent || e is KeyRepeatEvent;
        return;
      }
      if (e.logicalKey == LogicalKeyboardKey.controlLeft ||
          e.logicalKey == LogicalKeyboardKey.controlRight) {
        _isCtrlHeld = e is KeyDownEvent || e is KeyRepeatEvent;
        return;
      }
      if (_isCtrlHeld) {
        if (e.logicalKey == LogicalKeyboardKey.keyY &&
            (e is KeyDownEvent || e is KeyRepeatEvent)) {
          await redo(context);
          return;
        }
        if (e.logicalKey == LogicalKeyboardKey.keyZ &&
            (e is KeyDownEvent || e is KeyRepeatEvent)) {
          if (_isShiftHeld) {
            await redo(context);
          } else {
            await undo(context);
          }
          return;
        }
      }
      if (e.logicalKey == LogicalKeyboardKey.escape && e is KeyUpEvent) {
        setState(() {
          _selectionRange = null;
          _originalSelectionRange = null;
          _selectedOligos.clear();
        });
        return;
      }
      if (e.logicalKey == LogicalKeyboardKey.arrowLeft ||
          e.logicalKey == LogicalKeyboardKey.arrowRight) {
        final delta = e.logicalKey == LogicalKeyboardKey.arrowRight ? 1 : -1;
        if (e is KeyDownEvent) {
          //print('KeyDownEvent');
          _keyboardMoveStart(context, delta);
          return;
        }
        if (e is KeyRepeatEvent) {
          //print('KeyRepeatEvent');
          _keyboardMoveRepeat(context, delta);
          return;
        }
        if (e is KeyUpEvent) {
          //print('KeyUpEvent');
          await _keyboardMoveEnd(context);
          return;
        }
      }
    } catch (err) {
      print('Error handling key event $e ${e.logicalKey}: $err');
      rethrow;
    }
  }

  Widget _buildEditArea(BuildContext context) {
    final forwardLayout = ref.watch(layoutNotifierProvider(forward: true));
    final backwardLayout = ref.watch(layoutNotifierProvider(forward: false));
    final pending = ref.watch(pendingOligoStateNotifierProvider);
    for (var id in pending.originalRows.keys) {
      final oligo = decodeOligo(ref.watch(sequenceDatabaseNotifierProvider
          .select((db) => db.getSequence(id)!)))!;
      final originalRow = pending.originalRows[id]!;
      // Ensure, at minimum, that a dummy object will be left in the tree.
      final layout = oligo.forward ? forwardLayout : backwardLayout;
      final currentRowIndex =
          layout.indexWhere((row) => row.oligos.any((other) => other.id == id));
      if (currentRowIndex == originalRow) continue;
      // Create the dummy object in the original row.
      while (layout.length <= originalRow) {
        layout.add(OligoLayout(
          oligos: [],
          spaceIndents: [],
        ));
      }
      // Add the dummy to the layout data.
      final original = layout[originalRow];
      if (original.dummies.any((dummy) => dummy == id)) continue;
      layout[originalRow] = original.copyWith(
        dummies: [...original.dummies, id],
      );
    }
    return Shortcuts(
      shortcuts: {
        LogicalKeySet(LogicalKeyboardKey.arrowLeft): const DoNothingIntent(),
        LogicalKeySet(LogicalKeyboardKey.arrowRight): const DoNothingIntent(),
      },
      child: KeyboardListener(
        focusNode: _keyboardFocusNode,
        onKeyEvent: (e) => _onKeyEvent(context, e),
        child: MouseRegion(
          opaque: false,
          hitTestBehavior: HitTestBehavior.translucent,
          cursor: _cursorOverride ?? MouseCursor.defer,
          onEnter: (details) => _keyboardFocusNode.requestFocus(),
          child: Scrollbar(
            controller: _hScrollController,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _hScrollController,
              scrollDirection: Axis.horizontal,
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Stack(
                    children: [
                      _buildBackground(context),
                      BackgroundOverlay(highlightOligos: _highlightOligos),
                      // The sequences must be last for hit testing to work consistently.
                      // Otherwise, tree changes above can result in prematurely cancelled
                      // onMove/onResize events.
                      _buildSequenceDisplay(
                        context,
                        forwardLayout: forwardLayout,
                        backwardLayout: backwardLayout,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String get _selectionMessage {
    String msg =
        _cursorPosition.isNotEmpty ? 'Col ${_cursorPosition.last}' : '';
    if (_selectedOligos.isNotEmpty) {
      msg += ' (${_selectedOligos.length} selected)';
    }
    return msg;
  }

  Widget _buildInfoArea(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4.0, right: 4.0),
        child: Container(
          color: Theme.of(context).cardColor,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      _infoOligo?.id ?? '',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontFamily: kFont,
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 10.0,
                          ),
                    ),
                  ),
                  SizedBox(width: 8),
                  if (_infoOligo != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
                      child: Text(
                        'Start: ${_infoOligo!.start + 1}, End: ${_infoOligo!.end + 1}, Length: ${_infoOligo!.length}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontFamily: kFont,
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 10.0,
                            ),
                      ),
                    ),
                  //Visibility(
                  //  visible: _infoOligo != null,
                  //  child: Padding(
                  //    padding: const EdgeInsets.all(4),
                  //    child: Text(
                  //      '${_infoOligo?.length} bp',
                  //      style: Theme.of(context)
                  //          .textTheme
                  //          .bodyMedium
                  //          ?.copyWith(
                  //            fontFamily: kFont,
                  //            color:
                  //                Theme.of(context).colorScheme.onSurface,
                  //            fontSize: 10.0,
                  //          ),
                  //    ),
                  //  ),
                  //),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (!_resizing && _selectionRange != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
                      child: Column(
                        children: [
                          Tooltip(
                            message: 'Melting temperature of the selection',
                            child: Text(
                              'Tm ${calculateTm(_seqForOligoRaw(_selectionRange!.start, _selectionRange!.length, true))}°C',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontFamily: kFont,
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                    fontSize: 10.0,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (!_resizing && _selectionRange != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
                      child: Text(
                        'Start: ${_selectionRange!.start}, End: ${_selectionRange!.end + 1}, Length: ${_selectionRange!.length}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontFamily: kFont,
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 10.0,
                            ),
                      ),
                    ),
                  if (_resizing && _dragOligo != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
                      child: Text(
                        '${_dragOligo!.length} bp',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontFamily: kFont,
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 10.0,
                            ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Text(
                      _selectionMessage,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontFamily: kFont,
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 10.0,
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          ..._buildHeader(context),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildEditArea(context),
                MouseRegion(
                  opaque: false,
                  hitTestBehavior: HitTestBehavior.translucent,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    opacity: _isHelpHeld ? 1.0 : 0.0,
                    child: Center(
                      child: Container(
                        color: Colors.black.withAlpha(200),
                        child: Padding(
                          padding: const EdgeInsets.all(64.0),
                          child: Text(
                              'This is the help menu. I still need to make it.'),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildInfoArea(context),
        ]);
  }
}

class BackgroundOverlay extends ConsumerWidget {
  final Set<String> highlightOligos;

  const BackgroundOverlay({super.key, required this.highlightOligos});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysis = ref.watch(liveThermoAnalysisNotifierProvider);
    return Stack(children: [
      ThermoLower(highlightOligos: highlightOligos, analysis: analysis),
      ThermoUpper(highlightOligos: highlightOligos, analysis: analysis),
      // Build the overlay that shows sticky ends ||||
      TickOverlay(highlightOligos: highlightOligos, analysis: analysis),
    ]);
  }
}

class _ColoredSeq extends StatefulWidget {
  final String seq;
  final LinkingOligo oligo;
  final bool resizing;
  final bool selected;
  final bool Function(int, String) isBaseHighlighted;
  final bool Function(int, String) isBaseSelected;
  final void Function() onSelected;
  final void Function({
    required BuildContext context,
    required LinkingOligo oligo,
    required DragStartDetails details,
  }) onMoveStart;
  final void Function({
    required BuildContext context,
    required LinkingOligo oligo,
    required DragUpdateDetails details,
  }) onMoveUpdate;
  final void Function({
    required BuildContext context,
    required LinkingOligo oligo,
    required DragEndDetails details,
  }) onMoveEnd;
  final void Function({
    required BuildContext context,
    required LinkingOligo oligo,
    required bool left,
    required DragStartDetails details,
  }) onResizeStart;
  final void Function({
    required BuildContext context,
    required LinkingOligo oligo,
    required bool left,
    required DragUpdateDetails details,
  }) onResizeUpdate;
  final void Function({
    required BuildContext context,
    required LinkingOligo oligo,
    required DragEndDetails details,
  }) onResizeEnd;
  final void Function(BuildContext context) onDelete;
  final void Function(BuildContext context) onMouseEnter;
  final void Function(BuildContext context) onMouseExit;

  final void Function(BuildContext context) onFlipDirection;
  final void Function(BuildContext context, {bool complement}) onCopy;
  final void Function(BuildContext context) onRename;
  final String? error;
  final bool noHover;
  final int numSelected;

  const _ColoredSeq({
    required this.seq,
    required this.oligo,
    required this.selected,
    required this.isBaseHighlighted,
    required this.isBaseSelected,
    required this.onSelected,
    required this.onMoveStart,
    required this.onMoveUpdate,
    required this.onMoveEnd,
    required this.onResizeStart,
    required this.onResizeUpdate,
    required this.onResizeEnd,
    this.error,
    required this.resizing,
    required this.onDelete,
    required this.onMouseEnter,
    required this.onMouseExit,
    required this.onFlipDirection,
    required this.onCopy,
    required this.onRename,
    required this.numSelected,
    this.noHover = false,
  });

  @override
  State<_ColoredSeq> createState() => __ColoredSeqState();
}

class __ColoredSeqState extends State<_ColoredSeq> {
  bool _hovering = false;
  bool get _isHovering => _hovering && !widget.noHover;
  bool get _active => widget.resizing || _isHovering;

  String? get _error {
    return widget.error;
  }

  void showContextMenu(
    BuildContext context,
    Offset position,
  ) async {
    if (!widget.selected) widget.onSelected();
    await ContextMenu(
      entries: <ContextMenuEntry>[
        MenuHeader(
            text: widget.numSelected == 1
                ? '>${widget.oligo.id}'
                : '${widget.numSelected} selected'),
        MenuItem(
          label: 'Flip Direction',
          icon: Icons.vertical_align_center,
          onSelected: () => widget.onFlipDirection(context),
        ),
        const MenuDivider(),
        MenuItem(
          label: 'Copy',
          icon: Icons.copy,
          onSelected: () => widget.onCopy(context),
        ),
        MenuItem(
          label: 'Copy Complement',
          icon: Icons.copy_rounded,
          onSelected: () => widget.onCopy(context, complement: true),
        ),
        if (widget.numSelected == 1)
          MenuItem(
            label: 'Rename',
            icon: Icons.edit,
            onSelected: () => widget.onRename(context),
          ),
        MenuItem(
          label: 'Delete',
          icon: Icons.delete,
          onSelected: () => widget.onDelete(context),
        ),
      ],
      position: position,
      padding: const EdgeInsets.all(8.0),
    ).show(context);
  }

  Widget _buildHandleInner(
    BuildContext context,
    LinkingOligo oligo,
    bool left,
  ) =>
      MouseRegion(
        opaque: false,
        hitTestBehavior: HitTestBehavior.translucent,
        cursor: left
            ? SystemMouseCursors.resizeLeft
            : SystemMouseCursors.resizeRight,
        child: Row(
          children: [
            Row(
              children: [
                if (!left)
                  Text(
                    _isHovering || widget.resizing ? '›' : '-',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFamily: kFont,
                          color: Colors.white.withAlpha(100),
                          fontSize: 14,
                        ),
                  ),
                Text(
                  (left && oligo.forward) || (!left && !oligo.forward)
                      ? '5\''
                      : '3\'',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontFamily: kFont,
                        color: ((left && oligo.forward) ||
                                    (!left && !oligo.forward)
                                ? Colors.red
                                : Colors.blue)
                            .withAlpha(100),
                        fontSize: 14,
                      ),
                ),
                if (left)
                  Text(
                    _isHovering || widget.resizing ? '‹' : '-',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFamily: kFont,
                          color: Colors.white.withAlpha(100),
                          fontSize: 14,
                        ),
                  ),
              ],
            ),
          ],
        ),
      );

  Widget _buildHandle(BuildContext context, LinkingOligo oligo, bool left) {
    return GestureDetector(
      key: ValueKey('handle-${oligo.id}-${left ? 'left' : 'right'}'),
      behavior: HitTestBehavior.translucent,
      onPanStart: (details) => widget.onResizeStart(
          context: context, oligo: widget.oligo, left: left, details: details),
      onPanUpdate: (details) => widget.onResizeUpdate(
          context: context, oligo: widget.oligo, left: left, details: details),
      onPanEnd: (details) => widget.onResizeEnd(
          context: context, oligo: widget.oligo, details: details),
      child: _buildHandleInner(context, oligo, left),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = textSize(
        widget.seq,
        Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontFamily: kFont,
              fontSize: 14,
            ));
    return Container(
      //color: Colors.pink,
      child: MouseRegion(
        key: ValueKey('root-${widget.oligo.id}'),
        opaque: false,
        hitTestBehavior: HitTestBehavior.translucent,
        onEnter: (_) {
          setState(() => _hovering = true);
          widget.onMouseEnter(context);
        },
        onExit: (_) {
          setState(() => _hovering = false);
          widget.onMouseExit(context);
        },
        child: Row(
          children: [
            _buildHandle(context, widget.oligo, true),
            GestureDetector(
              key: ValueKey('body-${widget.oligo.id}'),
              behavior: HitTestBehavior.translucent,
              onTap: widget.onSelected,
              onSecondaryTapUp: (details) =>
                  showContextMenu(context, details.globalPosition),
              //onPanDown: ,
              onPanStart: (details) => widget.onMoveStart(
                  context: context, oligo: widget.oligo, details: details),
              onPanUpdate: (details) {
                print('Move update: ${widget.oligo.id}');
                widget.onMoveUpdate(
                    context: context, oligo: widget.oligo, details: details);
              },
              onPanEnd: (details) {
                print('Move end: ${widget.oligo.id}');
                widget.onMoveEnd(
                    context: context, oligo: widget.oligo, details: details);
              },
              child: Stack(
                children: [
                  Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeInOut,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: widget.selected
                              ? Colors.yellow
                              : Colors.transparent,
                          width: 1.0,
                          strokeAlign: BorderSide.strokeAlignInside,
                        ),
                      ),
                      child: SizedBox(
                        width: size.width - 2,
                        height: size.height - 2,
                      ),
                    ),
                  ),
                  Container(
//                    color: Colors.cyan,
                    child: Material(
                      color: _active
                          ? Colors.white.withAlpha(16)
                          : Colors.transparent,
                      child: Row(
                        children: widget.seq
                            .split('')
                            .asMap()
                            .map(
                              (i, base) => MapEntry(
                                i,
                                _SequenceBase(
                                  base: base,
                                  error: _error != null,
                                  highlight: _isHovering,
                                  forward: widget.oligo.forward,
                                  underMouse: _isHovering &&
                                      widget.isBaseHighlighted(i, base),
                                  selected: widget.isBaseSelected(i, base),
                                ),
                              ),
                            )
                            .values
                            .toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildHandle(context, widget.oligo, false),
          ],
        ),
      ),
    );
  }
}

class _SequenceBase extends StatefulWidget {
  final String base;
  final bool error;
  final bool selected;
  final bool underMouse;
  final bool highlight;
  final bool forward;

  const _SequenceBase({
    required this.base,
    this.error = false,
    required this.selected,
    required this.highlight,
    required this.underMouse,
    required this.forward,
  });

  @override
  State<_SequenceBase> createState() => __SequenceBaseState();
}

class __SequenceBaseState extends State<_SequenceBase> {
  Color get _ordinaryBackgroundColor {
    return Colors.blue;
  }

  Color get backgroundColor {
    if (widget.error) {
      return Colors.red.withAlpha(50);
    }
    if (widget.selected) {
      return Color.alphaBlend(
        Colors.white.withAlpha(48),
        _ordinaryBackgroundColor,
      ).withAlpha(100);
    }
    return widget.underMouse
        ? _ordinaryBackgroundColor.withAlpha(140)
        : widget.highlight
            ? _ordinaryBackgroundColor.withAlpha(32)
            : Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
      ),
      child: Text(
        widget.base,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontFamily: kFont,
              color: colorForBase(widget.base),
              fontSize: 14,
            ),
      ),
    );
  }
}

class LineTick extends StatefulWidget {
  final int index;
  final bool visible;
  final bool selected;
  final bool hovering; // force/override
  final bool error;
  final bool sticky;
  final void Function() onMouseEnter;
  final void Function() onMouseExit;
  final void Function(PointerHoverEvent) onMouseUpdate;
  final void Function(DragStartDetails) onDragStart;
  final void Function(DragUpdateDetails) onDragUpdate;
  final void Function(DragEndDetails) onDragEnd;

  const LineTick({
    super.key,
    required this.index,
    required this.visible,
    required this.selected,
    required this.hovering,
    required this.error,
    required this.sticky,
    required this.onMouseEnter,
    required this.onMouseExit,
    required this.onMouseUpdate,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  @override
  State<LineTick> createState() => _LineTickState();
}

class _LineTickState extends State<LineTick> {
  bool _hovering = false;

  bool get isHovering => _hovering || widget.hovering;

  Color get fillColor {
    if (widget.error) {
      return widget.selected
          ? Color.alphaBlend(
              Colors.orange.withAlpha(60), Colors.red.withAlpha(32))
          : Colors.red.withAlpha(32);
    }
    if (widget.sticky) {
      return widget.selected
          ? Color.alphaBlend(
              Colors.yellow.withAlpha(110), Colors.green.withAlpha(32))
          : Colors.green.withAlpha(32);
    }
    return widget.selected ? Colors.yellow.withAlpha(72) : Colors.transparent;
  }

  Color get lineColor {
    if (_hovering) {
      return Colors.white.withAlpha(200);
    }
    if (widget.error) {
      return widget.selected
          ? Color.alphaBlend(
              Colors.yellow.withAlpha(192), Colors.red.withAlpha(32))
          : Colors.red.withAlpha(100);
    }
    if (widget.sticky) {
      return widget.selected
          ? Color.alphaBlend(
              Colors.yellow.withAlpha(110), Colors.green.withAlpha(32))
          : Colors.green.withAlpha(100);
    }
    return widget.selected
        ? Colors.yellow.withAlpha(192)
        : Colors.white.withAlpha(70);
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      opaque: false,
      hitTestBehavior: HitTestBehavior.translucent,
      onEnter: (_) {
        widget.onMouseEnter();
        setState(() => _hovering = true);
      },
      onExit: (_) {
        widget.onMouseExit();
        setState(() => _hovering = false);
      },
      onHover: (details) {
        widget.onMouseUpdate(details);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanStart: (details) => widget.onDragStart(details),
        onPanUpdate: (details) => widget.onDragUpdate(details),
        onPanEnd: (details) => widget.onDragEnd(details),
        child: Container(
          color: fillColor,
          width: textSize(
              ' ',
              Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontFamily: kFont,
                    fontSize: 14,
                  )).width,
          child: Visibility(
            visible: widget.selected || isHovering || widget.visible,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                OverflowBox(
                  minHeight: 128,
                  maxWidth: 128,
                  alignment: Alignment.topLeft,
                  child: _buildText(
                    context,
                    _hovering || widget.visible ? widget.index.toString() : ' ',
                  ),
                ),
                Center(
                  child: Visibility(
                    visible: widget.selected || isHovering || widget.visible,
                    child: Container(
                      width: 1,
                      color: lineColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TickOverlay extends ConsumerWidget {
  final Set<String> highlightOligos;
  final ThermoAnalysis analysis;

  const TickOverlay(
      {super.key, required this.highlightOligos, required this.analysis});

  Widget _buildAlignmentTickSpan(
    BuildContext context, {
    required int spaceIndex,
    required String span,
    Color Function(String)? color,
  }) {
    final size = textSize(
      ' ',
      Theme.of(context).textTheme.bodyMedium!.copyWith(
            fontFamily: kFont,
            fontSize: 14,
          ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: size.width * (spaceIndex + 3)),
        ...span.split('').map((c) => SizedBox(
              width: size.width,
              height: size.height,
              child: Text(
                c == '^' ? '|' : c,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontFamily: kFont,
                      fontSize: 14,
                      color: color?.call(c),
                    ),
              ),
            )),
      ],
    );
  }

  Widget _buildAlignmentTicks(
    BuildContext context,
    WidgetRef ref,
    List<OligoLayout> layout,
    Map<String, Map<String, ThermoResult>> thermo,
  ) {
    final viewOligos = ref.watch(viewOligosNotifierProvider);
    final spans = <List<Widget>>[];
    for (final line in layout) {
      final row = <Widget>[];
      for (var i = 0; i < line.oligos.length; i++) {
        final oligo = line.oligos[i];
        int spaceIndex = line.spaceIndents[i];
        List<String> span = (' ' * oligo.length).split('');
        final highlight = highlightOligos.contains(oligo.id);
        for (var thermoId in thermo.keys) {
          final results = thermo[thermoId]!;
          for (var otherId in results.keys) {
            // Ignore results that don't involve this oligo.
            if (thermoId != oligo.id && otherId != oligo.id) continue;
            final other = oligo.id == otherId
                ? viewOligos.firstWhere((o) => o.id == thermoId)
                : viewOligos.firstWhere((o) => o.id == otherId);
            final intersect = oligo.intersectWith(other);
            if (intersect == null) continue;
            final start = intersect.start - oligo.start;
            final end = start + intersect.length;
            final forceHighlight = highlight ||
                highlightOligos.contains(thermoId) ||
                highlightOligos.contains(otherId);
            final c = forceHighlight ? '^' : '|';
            for (var j = start; j < end; j++) {
              // Special hack here where we use ^ as a highlight marker
              // that should be fully opaque. It is easier and faster
              // than doing it some other way.
              // Don't overwrite existing ^ markers with a non-bolded |
              if (span[j] != '^') span[j] = c;
            }
          }
        }
        row.add(_buildAlignmentTickSpan(
          context,
          span: span.join(),
          spaceIndex: spaceIndex + (3 * i).clamp(0, 3),
          color: (c) => c == '^'
              ? Colors.white.withAlpha(240)
              : Colors.white.withAlpha(48),
        ));
      }
      spans.add(row);
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: spans
          .map((s) => [
                SizedBox(height: 4),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: s,
                ),
              ])
          .expand((e) => e)
          .toList(),
    );
  }

  Widget _buildTickOverlay(
    BuildContext context,
    WidgetRef ref, {
    required Map<String, Map<String, ThermoResult>> thermo,
    required List<OligoLayout> forwardLayout,
    required List<OligoLayout> backwardLayout,
  }) {
    final sz = textSize(
        ' ',
        Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontFamily: kFont,
              fontSize: 14,
            ));
    return MouseRegion(
      opaque: false,
      hitTestBehavior: HitTestBehavior.translucent,
      child: Stack(children: [
        Padding(
          padding: EdgeInsets.only(
            top: sz.height + 100.0,
          ),
          child: _buildAlignmentTicks(
            context,
            ref,
            forwardLayout,
            thermo,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(
            top: (sz.height + 22) * forwardLayout.length + sz.height + 96.0,
          ),
          child: _buildAlignmentTicks(
            context,
            ref,
            backwardLayout,
            thermo,
          ),
        )
      ]),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _buildTickOverlay(
      context,
      ref,
      thermo: analysis,
      forwardLayout: ref.watch(layoutNotifierProvider(forward: true)),
      backwardLayout: ref.watch(layoutNotifierProvider(forward: false)),
    );
  }
}

class ThermoUpper extends ConsumerWidget {
  final Set<String> highlightOligos;
  final ThermoAnalysis analysis;

  const ThermoUpper({
    super.key,
    required this.highlightOligos,
    required this.analysis,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: _buildChildren(context, ref),
    );
  }

  List<Widget> _buildChildren(
    BuildContext context,
    WidgetRef ref,
  ) =>
      analysis.entries
          .map((m) => MouseRegion(
                opaque: false,
                hitTestBehavior: HitTestBehavior.translucent,
                child: Padding(
                  padding: const EdgeInsets.only(top: 32.0),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: m.value
                          .map((otherId, result) {
                            // Note: watch is unnecessary here.
                            final (a, b) = ref.read(
                                viewOligosNotifierProvider.select((oligos) => (
                                      oligos.firstWhere((o) => o.id == otherId),
                                      oligos.firstWhere((o) => o.id == m.key)
                                    )));
                            final intersect = a.intersectWith(b)!;
                            final tmText = 'Tm ${result.tm}°C';
                            final tsz = textSize(
                                ' ',
                                Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .copyWith(
                                      fontFamily: kFont,
                                      fontSize: 10,
                                    )).width;
                            return MapEntry(
                                otherId,
                                Padding(
                                  padding: EdgeInsets.only(
                                    left: (3 + intersect.start) *
                                        textSize(
                                            ' ',
                                            Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(
                                                  fontFamily: kFont,
                                                  fontSize: 14,
                                                )).width,
                                  ),
                                  child: IntrinsicWidth(
                                    child: Container(
                                      constraints: BoxConstraints(
                                        minWidth: max(
                                          tmText.length * tsz,
                                          intersect.length *
                                              textSize(
                                                  ' ',
                                                  Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium!
                                                      .copyWith(
                                                        fontFamily: kFont,
                                                        fontSize: 14,
                                                      )).width,
                                        ),
                                      ),
                                      child: AnimatedOpacity(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                        opacity:
                                            highlightOligos.contains(m.key) ||
                                                    highlightOligos
                                                        .contains(otherId)
                                                ? 1.0
                                                : 0.4,
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Container(
                                                height: 0.5,
                                                color:
                                                    Colors.white.withAlpha(100),
                                              ),
                                            ),
                                            Text(
                                              tmText, // ΔG -10.0 kcal/mol
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    fontFamily: kFont,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface,
                                                    fontSize: 10.0,
                                                  ),
                                            ),
                                            Expanded(
                                              child: Container(
                                                height: 0.5,
                                                color:
                                                    Colors.white.withAlpha(100),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ));
                          })
                          .values
                          .toList()),
                ),
              ))
          .toList();
}

class ThermoLower extends ConsumerWidget {
  final Set<String> highlightOligos;
  final ThermoAnalysis analysis;

  const ThermoLower({
    super.key,
    required this.highlightOligos,
    required this.analysis,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: _buildChildren(context, ref),
    );
  }

  List<Widget> _buildChildren(
    BuildContext context,
    WidgetRef ref,
  ) {
    return analysis.entries
        .map((m) => Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: m.value
                      .map((otherId, result) {
                        // Note: watch is unnecessary here.
                        final (a, b) = ref.read(
                            viewOligosNotifierProvider.select((oligos) => (
                                  oligos.firstWhere((o) => o.id == otherId),
                                  oligos.firstWhere((o) => o.id == m.key)
                                )));
                        final intersect = a.intersectWith(b)!;
                        final dgText = 'ΔG ${result.dg} kcal/mol';
                        final tsz = textSize(
                            ' ',
                            Theme.of(context).textTheme.bodyMedium!.copyWith(
                                  fontFamily: kFont,
                                  fontSize: 10,
                                )).width;
                        return MapEntry(
                            otherId,
                            Padding(
                              padding: EdgeInsets.only(
                                left: (3 + intersect.start) *
                                    textSize(
                                        ' ',
                                        Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .copyWith(
                                              fontFamily: kFont,
                                              fontSize: 14,
                                            )).width,
                              ),
                              child: IntrinsicWidth(
                                child: Container(
                                  constraints: BoxConstraints(
                                    minWidth: max(
                                        intersect.length *
                                            textSize(
                                                ' ',
                                                Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium!
                                                    .copyWith(
                                                      fontFamily: kFont,
                                                      fontSize: 14,
                                                    )).width,
                                        dgText.length * tsz),
                                  ),
                                  child: Center(
                                    child: AnimatedOpacity(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                      opacity: highlightOligos
                                                  .contains(m.key) ||
                                              highlightOligos.contains(otherId)
                                          ? 1.0
                                          : 0.4,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Container(
                                              height: 0.5,
                                              color:
                                                  Colors.white.withAlpha(100),
                                            ),
                                          ),
                                          Text(
                                            dgText,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  fontFamily: kFont,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                  fontSize: 10.0,
                                                ),
                                          ),
                                          Expanded(
                                            child: Container(
                                              height: 0.5,
                                              color:
                                                  Colors.white.withAlpha(100),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ));
                      })
                      .values
                      .toList()),
            ))
        .toList();
  }
}

Widget _buildText(BuildContext context, String text) => Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontFamily: kFont,
            fontSize: 14,
          ),
    );

Widget _buildBase(BuildContext context, String base) => Text(
      base,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontFamily: kFont,
            color: colorForBase(base),
            fontSize: 14,
          ),
    );

class LinkingPCRPageScoped extends StatefulWidget {
  const LinkingPCRPageScoped({super.key});

  @override
  State<LinkingPCRPageScoped> createState() => _LinkingPCRPageScopedState();
}

class _LinkingPCRPageScopedState extends State<LinkingPCRPageScoped> {
  //final _layoutNotifier = LayoutNotifier();

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        //editorStateNotifierProvider.overrideWith(() => EditorStateNotifier()),
        thermoAnalysisNotifierProvider
            .overrideWith(() => ThermoAnalysisNotifier()),
        pendingOligoStateNotifierProvider
            .overrideWith(() => PendingOligoStateNotifier()),
        viewOligosNotifierProvider.overrideWith(() => ViewOligosNotifier()),
        //layoutNotifierProvider(forward: true).overrideWith(() => _layoutNotifier),
        //layoutNotifierProvider(forward: false).overrideWith(() => _layoutNotifier),
      ],
      child: LinkingPCRPage(),
    );
  }
}
