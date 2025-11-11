import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oligotool/api.dart';
import 'package:oligotool/autosave.dart';
import 'package:oligotool/bioutil.dart';
import 'package:oligotool/linking_pcr_page.dart';
import 'package:oligotool/sequence_database.dart';
import 'package:oligotool/storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'linking_pcr_state.g.dart';

class Range {
  int start;
  int end;

  int get length => end - start + 1;

  Range({required this.start, required this.end}) {
    if (start > end) {
      // Swap start and end if start is greater than end
      final temp = start;
      start = end;
      end = temp;
    }
  }

  bool hasOverlap(Range other) {
    return (start <= other.end && end >= other.start);
  }

  bool contains(int position) => position >= start && position <= end;

  Range growToInclude(int position) {
    if (position < start) {
      return Range(start: position, end: end);
    } else if (position > end) {
      return Range(start: start, end: position);
    }
    return this; // No change
  }

  @override
  String toString() => 'Selection(start: $start, end: $end)';
}

class LinkingOligo {
  final String id;
  final bool forward;
  final int start;
  final int length;

  int get end => start + length;

  int get halfway => start + (length ~/ 2);

  factory LinkingOligo.fromJson(Map<String, dynamic> json) => LinkingOligo(
        id: json['i'] as String,
        forward: (json['f'] as num).toInt() == 1,
        start: json['s'] as int,
        length: json['l'] as int,
      );

  Map<String, dynamic> toJson() => {
        'i': id,
        'f': forward ? 1 : 0,
        's': start,
        'l': length,
      };

  bool overlaps(LinkingOligo other) {
    return (start >= other.start && start < other.end) ||
        (end > other.start && end <= other.end) ||
        (other.start >= start && other.start < end) ||
        (other.end > start && other.end <= end);
  }

  Range get range => Range(start: start, end: end);

  LinkingOligo? intersectWith(LinkingOligo other) {
    if (!overlaps(other)) return null;
    final start_ = max(start, other.start);
    final end_ = min(end, other.end);
    return LinkingOligo(
      id: id,
      forward: forward,
      start: start_,
      length: end_ - start_,
    );
  }

  bool contains(int index) {
    return index >= start && index < end;
  }

  const LinkingOligo({
    required this.id,
    required this.forward,
    required this.start,
    required this.length,
  });

  LinkingOligo copyWith({
    String? id,
    bool? forward,
    int? start,
    int? length,
  }) {
    return LinkingOligo(
      id: id ?? this.id,
      forward: forward ?? this.forward,
      start: start ?? this.start,
      length: length ?? this.length,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    return other is LinkingOligo &&
        other.id == id &&
        other.forward == forward &&
        other.start == start &&
        other.length == length;
  }

  @override
  int get hashCode =>
      id.hashCode ^ forward.hashCode ^ start.hashCode ^ length.hashCode;

  @override
  String toString() {
    return 'LinkingOligo(id: $id, forward: $forward, start: $start, end: $end, length: $length)';
  }
}

enum EditorActionType {
  delete,
  update,
  multiUpdate,
  multiDelete,
  multiAction;

  static EditorActionType fromString(String str) {
    switch (str) {
      case 'd':
        return EditorActionType.delete;
      case 'u':
        return EditorActionType.update;
      case 'mu':
        return EditorActionType.multiUpdate;
      case 'md':
        return EditorActionType.multiDelete;
      case 'ma':
        return EditorActionType.multiAction;
      default:
        throw ArgumentError('Unknown EditorActionType: $str');
    }
  }

  @override
  String toString() {
    switch (this) {
      case EditorActionType.delete:
        return 'd';
      case EditorActionType.update:
        return 'u';
      case EditorActionType.multiUpdate:
        return 'mu';
      case EditorActionType.multiDelete:
        return 'md';
      case EditorActionType.multiAction:
        return 'ma';
    }
  }
}

abstract class EditorAction {
  EditorAction();

  Future<EditorState?> apply(
    EditorState state, {
    required BuildContext context,
    required Ref ref,
    bool undoable = true,
  });

  EditorAction get inverse;

  Map<String, dynamic> toJson();

  factory EditorAction.fromJson(Map<String, dynamic> json) {
    switch (EditorActionType.fromString(json['t'])) {
      case EditorActionType.delete:
        return DeleteAction.fromJson(json);
      case EditorActionType.update:
        return UpdateOligoAction.fromJson(json);
      case EditorActionType.multiUpdate:
        return MultiUpdateOligoAction.fromJson(json);
      case EditorActionType.multiDelete:
        return MultiDeleteAction.fromJson(json);
      case EditorActionType.multiAction:
        return MultiAction.fromJson(json);
    }
  }
}

class MultiDeleteAction extends EditorAction {
  final List<LinkingOligo> values;

  MultiDeleteAction({required this.values});

  @override
  Future<EditorState?> apply(
    EditorState state, {
    required BuildContext context,
    required Ref ref,
    bool undoable = true,
  }) async {
    await ref
        .read(sequenceDatabaseNotifierProvider.notifier)
        .removeSequences(values.map((v) => v.id).toList(), context: context);
    return state.copyWith(
      undos: undoable ? [...state.undos, this] : null,
      redos: undoable ? [] : null,
    );
  }

  @override
  EditorAction get inverse => MultiUpdateOligoAction(
        values: values
            .map((value) => MultiUpdateOligo(
                  value: value,
                  previous: null,
                ))
            .toList(),
      );

  factory MultiDeleteAction.fromJson(Map<String, dynamic> json) =>
      MultiDeleteAction(
        values: (json['v'] as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .map(LinkingOligo.fromJson)
            .toList(),
      );

  @override
  Map<String, dynamic> toJson() => {
        't': EditorActionType.multiDelete.toString(),
        'v': values.map((v) => v.toJson()).toList(),
      };
}

class DeleteAction extends EditorAction {
  final LinkingOligo value;

  DeleteAction({required this.value});

  @override
  Future<EditorState?> apply(
    EditorState state, {
    required BuildContext context,
    required Ref ref,
    bool undoable = true,
  }) async {
    await ref
        .read(sequenceDatabaseNotifierProvider.notifier)
        .removeSequence(value.id, context: context);
    return state.copyWith(
      undos: undoable ? [...state.undos, this] : null,
      redos: undoable ? [] : null,
    );
  }

  @override
  EditorAction get inverse {
    return UpdateOligoAction(value: value, previous: value);
  }

  factory DeleteAction.fromJson(Map<String, dynamic> json) => DeleteAction(
        value: LinkingOligo.fromJson(json['v'] as Map<String, dynamic>),
      );

  @override
  Map<String, dynamic> toJson() => {
        't': EditorActionType.delete.toString(),
        'v': value.toJson(),
      };
}

class MultiUpdateOligo {
  final LinkingOligo? value;
  final LinkingOligo? previous;

  MultiUpdateOligo({
    required this.value,
    required this.previous,
  });

  Map<String, dynamic> toJson() {
    return {
      'v': value?.toJson(),
      'p': previous?.toJson(),
    };
  }

  factory MultiUpdateOligo.fromJson(Map<String, dynamic> json) =>
      MultiUpdateOligo(
        value: json['v'] != null ? LinkingOligo.fromJson(json['v']) : null,
        previous: json['p'] != null ? LinkingOligo.fromJson(json['p']) : null,
      );
}

String encodeOligoDesc(LinkingOligo oligo) => jsonEncode({
      's': oligo.start,
      'l': oligo.length,
      'f': oligo.forward ? 1 : 0,
    });

class MultiUpdateOligoAction extends EditorAction {
  final List<MultiUpdateOligo> values;

  MultiUpdateOligoAction({
    required this.values,
  });

  @override
  Future<EditorState?> apply(
    EditorState state, {
    required BuildContext context,
    required Ref ref,
    bool undoable = true,
  }) async {
    final deleteOligos = <String>[];
    final addOligos = <LinkingOligo>[];
    for (final oligo in values) {
      if (oligo.value == null) {
        deleteOligos.add(oligo.previous!.id);
        continue;
      }
      addOligos.add(oligo.value!);
    }
    await ref.read(sequenceDatabaseNotifierProvider.notifier).addSequences(
          addOligos
              .map((o) => Sequence(
                    id: o.id,
                    type: SequenceType.dna,
                    data: seqForOligo(
                      ref,
                      templateId: state.templateId!,
                      start: o.start,
                      end: o.end,
                      forward: o.forward,
                    ),
                    timestamp: DateTime.now(),
                    description: encodeOligoDesc(o),
                  ))
              .toList(),
          // ignore: use_build_context_synchronously
          context: context,
          deleteIds: deleteOligos,
        );
    return state.copyWith(
      undos: undoable ? [...state.undos, this] : null,
      redos: undoable ? [] : null,
    );
  }

  @override
  EditorAction get inverse => MultiUpdateOligoAction(
        values: values
            .map((oligo) => MultiUpdateOligo(
                  value: oligo.previous,
                  previous: oligo.value,
                ))
            .toList(),
      );

  factory MultiUpdateOligoAction.fromJson(Map<String, dynamic> json) =>
      MultiUpdateOligoAction(
        values: (json['v'] as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .map(MultiUpdateOligo.fromJson)
            .toList(),
      );

  @override
  Map<String, dynamic> toJson() => {
        't': EditorActionType.multiUpdate.toString(),
        'v': values.map((v) => v.toJson()).toList(),
      };
}

class UpdateOligoAction extends EditorAction {
  final LinkingOligo value;
  final LinkingOligo? previous;

  UpdateOligoAction({
    required this.value,
    required this.previous,
  });

  @override
  Future<EditorState?> apply(
    EditorState state, {
    required BuildContext context,
    required Ref ref,
    bool undoable = true,
  }) async {
    // Update the sequence in the database.
    await ref.read(sequenceDatabaseNotifierProvider.notifier).addSequences([
      Sequence(
        id: value.id,
        type: SequenceType.dna,
        data: seqForOligo(
          ref,
          templateId: state.templateId!,
          start: value.start,
          end: value.end,
          forward: value.forward,
        ),
        timestamp: DateTime.now(),
        description: encodeOligoDesc(value),
      )
    ], context: context);
    // Update the oligo in the editor state.
    //final oligos = [...state.oligos];
    //final i = oligos.indexWhere((o) => o.id == value.id);
    //if (i != -1) {
    //  if (oligos[i] == value) return null; // No change.
    //  oligos[i] = value;
    //} else {
    //  oligos.add(value);
    //}
    return state.copyWith(
      //oligos: oligos,
      undos: undoable ? [...state.undos, this] : null,
      redos: undoable ? [] : null,
    );
  }

  @override
  EditorAction get inverse => previous != null
      ? UpdateOligoAction(value: previous!, previous: value)
      : DeleteAction(value: value);

  factory UpdateOligoAction.fromJson(Map<String, dynamic> json) =>
      UpdateOligoAction(
        value: LinkingOligo.fromJson(json['v'] as Map<String, dynamic>),
        previous: json['p'] != null
            ? LinkingOligo.fromJson(json['p'] as Map<String, dynamic>)
            : null,
      );

  @override
  Map<String, dynamic> toJson() => {
        't': EditorActionType.update.toString(),
        'v': value.toJson(),
        'p': previous?.toJson(),
      };
}

class MultiAction extends EditorAction {
  final List<EditorAction> actions;

  MultiAction({required this.actions});

  @override
  Future<EditorState?> apply(
    EditorState state, {
    required BuildContext context,
    required Ref ref,
    bool undoable = true,
  }) async {
    EditorState currentState = state;
    for (final action in actions) {
      final newState = await action.apply(
        currentState,
        context: context,
        ref: ref,
        undoable: false,
      );
      if (newState == null) continue; // no changes applied
      currentState = newState;
    }
    return currentState.copyWith(
      undos: undoable ? [...state.undos, this] : null,
      redos: undoable ? [] : null,
    );
  }

  @override
  EditorAction get inverse =>
      MultiAction(actions: actions.map((a) => a.inverse).toList());

  factory MultiAction.fromJson(Map<String, dynamic> json) => MultiAction(
        actions: (json['a'] as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .map(EditorAction.fromJson)
            .toList(),
      );

  @override
  Map<String, dynamic> toJson() => {
        't': EditorActionType.multiAction.toString(),
        'a': actions.map((a) => a.toJson()).toList(),
      };
}

LinkingOligo? decodeOligo(Sequence seq) {
  final desc = seq.description;
  if (desc == null || desc.isEmpty) return null;
  try {
    final decoded = jsonDecode(desc);
    final o = LinkingOligo(
      id: seq.id,
      forward: decoded['f'] as int == 1,
      start: decoded['s'],
      length: decoded['l'],
    );
    return o;
  } catch (_) {}
  return null;
}

Future<void> saveEditorState(
        FlutterSecureStorage storage, EditorState editorState) =>
    storage.write(
        key: kEditorStateKey, value: jsonEncode(editorState.toJson()));

Future<EditorState?> loadEditorState(FlutterSecureStorage storage) async {
  final body = await storage.read(key: kEditorStateKey);
  if (body == null) return null;
  return EditorState.fromJson(jsonDecode(body));
}

class EditorState {
  final String? templateId;
  final String? workingPath;
  final List<EditorAction> undos;
  final List<EditorAction> redos;
  final double? maxDeltaG;
  final int? maxOligoLength;

  EditorState({
    this.templateId,
    this.workingPath,
    this.undos = const [],
    this.redos = const [],
    this.maxDeltaG,
    this.maxOligoLength,
  });

  Map<String, dynamic> toJson() => {
        't': templateId,
        'w': workingPath,
        'u': undos.map((e) => e.toJson()).toList(),
        'r': redos.map((e) => e.toJson()).toList(),
        'd': maxDeltaG,
        'l': maxOligoLength,
      };

  factory EditorState.fromJson(Map<String, dynamic> json) => EditorState(
        templateId: json['t'] as String?,
        workingPath: json['w'] as String?,
        undos: (json['u'] as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .map(EditorAction.fromJson)
            .toList(),
        redos: (json['r'] as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .map(EditorAction.fromJson)
            .toList(),
        maxDeltaG: (json['d'] as num?)?.toDouble(),
        maxOligoLength: (json['l'] as num?)?.toInt(),
      );

  LinkingOligo? watchOligo(Ref ref, String id) {
    final seq = ref.watch(
        sequenceDatabaseNotifierProvider.select((db) => db.getSequence(id)));
    if (seq == null) return null;
    return decodeOligo(seq);
  }

  LinkingOligo? watchOligoRebuild(WidgetRef ref, String id) {
    final seq = ref.watch(
        sequenceDatabaseNotifierProvider.select((db) => db.getSequence(id)));
    if (seq == null) return null;
    return decodeOligo(seq);
  }

  LinkingOligo? getOligo(WidgetRef ref, String id) {
    final seq = ref.read(sequenceDatabaseNotifierProvider).getSequence(id);
    if (seq == null) return null;
    return decodeOligo(seq);
  }

  List<LinkingOligo> getOligos(WidgetRef ref) {
    final wp = workingPath;
    if (wp == null) return [];
    return ref
            .read(sequenceDatabaseNotifierProvider)
            .getChild(wp)
            ?.sequences
            .map(decodeOligo)
            .nonNulls
            .toList() ??
        [];
  }

  List<LinkingOligo> watchOligos(Ref ref) {
    final wp = workingPath;
    if (wp == null) return [];
    return ref
            .watch(sequenceDatabaseNotifierProvider
                .select((db) => db.getChild(wp)))
            ?.sequences
            .map(decodeOligo)
            .nonNulls
            .toList() ??
        [];
  }

  List<LinkingOligo> watchOligosRebuild(WidgetRef ref) {
    final wp = workingPath;
    if (wp == null) return [];
    return ref
            .watch(sequenceDatabaseNotifierProvider
                .select((db) => db.getChild(wp)))
            ?.sequences
            .map(decodeOligo)
            .nonNulls
            .toList() ??
        [];
  }

  Future<EditorState?> apply(
          BuildContext context, Ref ref, EditorAction action) =>
      action.apply(
        this,
        context: context,
        ref: ref,
      );

  Future<EditorState> undo(BuildContext context, Ref ref) async {
    if (undos.isEmpty) return this;
    final action = undos.last;
    final redoAction = action.inverse;
    final newState = await redoAction.apply(
      this,
      context: context,
      ref: ref,
      undoable: true,
    );
    if (newState == null) return this; // No changes applied.
    return newState.copyWith(
      //oligos: newState.oligos,
      undos: undos.sublist(0, undos.length - 1),
      redos: [...redos, action],
    );
  }

  Future<EditorState> redo(BuildContext context, Ref ref) async {
    if (redos.isEmpty) return this;
    final action = redos.last;
    final newState = await action.apply(
      this,
      context: context,
      ref: ref,
      undoable: true,
    );
    if (newState == null) return this; // No changes applied.
    return newState.copyWith(
      undos: [...undos, action],
      redos: redos.sublist(0, redos.length - 1),
    );
  }

  EditorState withMaxDeltaG(double? value) => EditorState(
        templateId: templateId,
        workingPath: workingPath,
        undos: undos,
        redos: redos,
        maxDeltaG: value,
        maxOligoLength: maxOligoLength,
      );

  EditorState withMaxOligoLength(int? value) => EditorState(
        templateId: templateId,
        workingPath: workingPath,
        undos: undos,
        redos: redos,
        maxDeltaG: maxDeltaG,
        maxOligoLength: value,
      );

  EditorState copyWith({
    String? templateId,
    List<EditorAction>? undos,
    List<EditorAction>? redos,
    String? workingPath,
    double? maxDeltaG,
    int? maxOligoLength,
  }) =>
      EditorState(
        templateId: templateId ?? this.templateId,
        workingPath: workingPath ?? this.workingPath,
        undos: undos ?? this.undos,
        redos: redos ?? this.redos,
        maxDeltaG: maxDeltaG ?? this.maxDeltaG,
        maxOligoLength: maxOligoLength ?? this.maxOligoLength,
      );
}

const String prelude = 'GTCCACATCCTAGTTCCCATGGCT';
const List<String> parts = <String>[
  'TAGTTCCCATGGCTCAGGAAGAGCCAGTGTGGTCCTCCGAATGACCACGTAGGAGATGCT',
  'GCATCCTCTACGAGTGCCGACCTTACTGGAAGTACT',
  'GGAATGACCTTCATGAAGTTGGGGGCAATGCCCCGGTAGAGGCCCCATACACCCTCCTGG',
  'TGTGGGAGGACCCTGTCCTACACAGCTTCATCTGGG',
];
const String seq =
    'GTCCACATCCTAGTTCCCATGGCTCAGGAAGAGCCAGTGTGGTCCTCCGAATGACCACGTAGGAGATGCTCACGGCTGGAATGACCTTCATGAAGTTGGGGGCAATGCCCCGGTAGAGGCCCCATACACCCTCCTGGGACAGGATGTGTCGAAGTAGACCCACCATGGAGACCTGCGGGCCACCCTCAATGGAGGCTGGAGGTGGTTGGAAGCCTGTTTTGAATAACAGCTCAAGTTACTGGCAGGCCCAGAAGTGCCACAATGTTGTCTGTGGTACTTCCCTGTACTTTTGACACCACTGAACTCTCAGGCCGATAAGTTACGTGGGAGCAGGTGGAACCCAAG';

const kEditorStateKey = 'editorState';

@Riverpod(keepAlive: true)
class EditorStateNotifier extends _$EditorStateNotifier with Autosave {
  final EditorState? initialValue;

  EditorStateNotifier({this.initialValue});

  LinkingOligo? watchOligo(String id) => state.watchOligo(ref, id);

  LinkingOligo? getOligo(WidgetRef ref, String id) => state.getOligo(ref, id);

  Future<void> _onSave() => saveEditorState(secureStorage, state);

  Future<void> undo(BuildContext context) async {
    state = await state.undo(context, ref);
    startSaveTimer(_onSave);
  }

  Future<void> redo(BuildContext context) async {
    state = await state.redo(context, ref);
    startSaveTimer(_onSave);
  }

  Future<void> apply(BuildContext context, EditorAction action,
      {bool undoable = true}) async {
    final newState = await state.apply(context, ref, action);
    if (newState == null) return;
    if (!context.mounted) return;
    state = newState;
    startSaveTimer(_onSave);
  }

  set maxDeltaG(double? value) {
    if (value == state.maxDeltaG) return;
    state = state.withMaxDeltaG(value);
    startSaveTimer(_onSave);
  }

  set maxOligoLength(int? value) {
    if (value == state.maxOligoLength) return;
    state = state.withMaxOligoLength(value);
    startSaveTimer(_onSave);
  }

  @override
  EditorState build() => initialValue ?? EditorState();
}

@Riverpod(
  keepAlive: true,
  dependencies: [
    EditorStateNotifier,
    SequenceDatabaseNotifier,
    ViewOligosNotifier,
  ],
)
class ThermoAnalysisNotifier extends _$ThermoAnalysisNotifier {
  @override
  ThermoAnalysis build() {
    final results = <String, Map<String, ThermoResult>>{};
    final templateId = ref
        .watch(editorStateNotifierProvider.select((state) => state.templateId));
    if (templateId == null) return results;
    final viewOligos = ref.watch(viewOligosNotifierProvider);
    final template = ref.watch(sequenceDatabaseNotifierProvider
        .select((db) => db.getSequence(templateId)));
    if (template == null) return {};
    final oligos = viewOligos;
    for (final oligo in oligos) {
      final others = <String, ThermoResult>{};
      for (final other in oligos) {
        // Don't compare with itself.
        if (other.id == oligo.id) continue;
        // Don't do double the work.
        if (results[other.id]?.containsKey(oligo.id) == true) continue;
        // Don't compare if they don't overlap.
        final intersect = oligo.intersectWith(other);
        if (intersect == null) continue;
        // Calculate the Tm et al for the intersection.
        others[other.id] = ref.read(calcThermoProvider(_seqForOligoRaw(
          start: intersect.start,
          length: intersect.length,
          forwards: oligo.forward,
          template: template.data,
        )));
      }
      if (others.isNotEmpty) {
        results[oligo.id] = others;
      }
    }
    return results;
  }
}

class PendingOligoState {
  final Map<String, LinkingOligo> oligos;
  final Map<String, int> originalRows;
  final Map<String, int> originalStarts;
  final Map<String, int> originalLengths;

  PendingOligoState({
    required this.oligos,
    required this.originalRows,
    required this.originalStarts,
    required this.originalLengths,
  });

  factory PendingOligoState.empty() {
    return PendingOligoState(
      oligos: {},
      originalRows: {},
      originalStarts: {},
      originalLengths: {},
    );
  }

  PendingOligoState copyWith({
    Map<String, LinkingOligo>? oligos,
    Map<String, int>? originalRows,
    Map<String, int>? originalStarts,
    Map<String, int>? originalLengths,
  }) {
    return PendingOligoState(
      oligos: oligos ?? this.oligos,
      originalRows: originalRows ?? this.originalRows,
      originalStarts: originalStarts ?? this.originalStarts,
      originalLengths: originalLengths ?? this.originalLengths,
    );
  }

  PendingOligoState clone() {
    return PendingOligoState(
      oligos: {...oligos.map((k, v) => MapEntry(k, v.copyWith()))},
      originalRows: {...originalRows},
      originalStarts: {...originalStarts},
      originalLengths: {...originalLengths},
    );
  }
}

@Riverpod(keepAlive: true)
class PendingOligoStateNotifier extends _$PendingOligoStateNotifier {
  void clear() {
    state = PendingOligoState.empty();
  }

  void updateAll(PendingOligoState newState) {
    state = newState;
  }

  void update(LinkingOligo oligo, int originalRow) {
    state = state.copyWith(
      oligos: {...state.oligos, oligo.id: oligo},
      originalRows: {...state.originalRows, oligo.id: originalRow},
    );
  }

  @override
  PendingOligoState build() => PendingOligoState.empty();
}

@Riverpod(
  keepAlive: true,
  dependencies: [
    EditorStateNotifier,
    PendingOligoStateNotifier,
    SequenceDatabaseNotifier,
  ],
)
class ViewOligosNotifier extends _$ViewOligosNotifier {
  @override
  List<LinkingOligo> build() {
    final workingPath = ref.watch(editorStateNotifierProvider
        .select((editorState) => editorState.workingPath));
    final List<LinkingOligo> oligos = workingPath != null
        ? ref
                .watch(sequenceDatabaseNotifierProvider
                    .select((db) => db.getChild(workingPath)))
                ?.sequences
                .map(decodeOligo)
                .nonNulls
                .toList() ??
            []
        : [];
    ref.watch(pendingOligoStateNotifierProvider).oligos.forEach((id, oligo) {
      final i = oligos.indexWhere((o) => o.id == id);
      if (i == -1) {
        oligos.add(oligo);
        return;
      }
      oligos[i] = oligo;
    });
    return oligos
      ..sort((a, b) {
        var c = a.start.compareTo(b.start);
        if (c != 0) return c;
        c = a.length.compareTo(b.length);
        if (c != 0) return c;
        return a.id.compareTo(b.id);
      });
  }
}

@riverpod
ThermoResult calcThermo(Ref ref, String seq) {
  final link = ref.keepAlive();
  Timer? timer;
  ref
    ..onDispose(() => timer?.cancel())
    ..onCancel(() => timer = Timer(const Duration(seconds: 30), () {
          print('disposing of thermo analysis for $seq');
          link.close();
        }))
    ..onResume(() => timer?.cancel());
  return ThermoResult(
    tm: calculateTm(seq),
    dg: 0.0,
  );
}

@Riverpod(
  keepAlive: true,
  dependencies: [
    EditorStateNotifier,
    SequenceDatabaseNotifier,
    ThermoAnalysisNotifier,
    PendingOligoStateNotifier,
    ViewOligosNotifier,
  ],
)
class LiveThermoAnalysisNotifier extends _$LiveThermoAnalysisNotifier {
  @override
  ThermoAnalysis build() {
    final pendingOligoState =
        ref.watch(pendingOligoStateNotifierProvider).oligos.values;
    final viewOligos = ref.watch(viewOligosNotifierProvider);
    final base = ref.watch(thermoAnalysisNotifierProvider);
    if (pendingOligoState.isEmpty) return {...base};
    final results = <String, Map<String, ThermoResult>>{};
    for (var key in base.keys) {
      results[key] = {...base[key]!};
    }
    final templateId = ref
        .watch(editorStateNotifierProvider.select((state) => state.templateId));
    if (templateId == null) return results;
    final template = ref.watch(sequenceDatabaseNotifierProvider
        .select((db) => db.getSequence(templateId)));
    if (template == null) return {};
    for (final oligo in pendingOligoState) {
      final others = results.containsKey(oligo.id)
          ? results[oligo.id]!
          : <String, ThermoResult>{};
      for (final other in viewOligos) {
        // Don't compare with itself.
        if (other.id == oligo.id) continue;
        // Don't do double the work.
        if (results[other.id]?.containsKey(oligo.id) == true) continue;
        // Don't compare if they don't overlap.
        final intersect = oligo.intersectWith(other);
        if (intersect == null) continue;
        // Calculate the Tm et al for the intersection.
        others[other.id] = ref.read(calcThermoProvider(_seqForOligoRaw(
          start: intersect.start,
          length: intersect.length,
          forwards: oligo.forward,
          template: template.data,
        )));
      }
      if (others.isNotEmpty) {
        results[oligo.id] = others;
      }
    }
    return results;
  }
}

String _seqForOligoRaw({
  required int start,
  required int length,
  required bool forwards,
  required String template,
}) {
  final sub = template.substring(start, start + length);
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
        case 'U':
          return 'A';
        default:
          return base; // Should not happen
      }
    }).join();
  }
  return sub;
}

List<OligoLayout> _layoutOligos(List<LinkingOligo> oligos) {
  final rows = <OligoLayout>[];
  const margin = 7; // account for the handle size
  for (final oligo in oligos) {
    // Try to find an appropriate row for it.
    bool foundRow = false;
    for (var i = 0; i < rows.length; i += 1) {
      // Try to find a row that does not collide with the oligo.
      final row = rows[i];
      bool collides = false;
      for (var other in row.oligos) {
        final startCollide = oligo.start >= (other.start - margin) &&
            oligo.start < (other.end + margin);
        final endCollide = oligo.end > (other.start - margin) &&
            oligo.end <= (other.end + margin);
        if (startCollide || endCollide) {
          // The oligo collides with an existing one.
          collides = true;
          break;
        }
      }
      if (!collides) {
        // Calculate the indentation.
        // If this is the first oligo in the row, it would be its start.
        // But it's not the first oligo.
        final indent = oligo.start -
            (row.spaceIndents.fold(0, (p, c) => p + c) +
                    row.oligos.fold(0, (p, c) => p + c.length) +
                    margin * row.oligos.length -
                    row.oligos.length)
                .toInt();
        if (indent < 0) {
          print(
              'Attempted to place oligo ${oligo.id} at negative indent: $indent on row $i, seq=${_seqForOligoRaw(
            start: oligo.start,
            length: oligo.length,
            forwards: oligo.forward,
            template: seq,
          )}');
          print('  oligo.start: ${oligo.start}');
          print('  oligo.end: ${oligo.end}');
          print('  oligo.length: ${oligo.length}');
          print('  row.oligos: ${row.oligos}');
          throw Exception('Invalid indentation: $indent');
        }
        // Row does not collide
        foundRow = true;
        row.spaceIndents.add(indent);
        row.oligos.add(oligo);
        break;
      }
    }
    if (!foundRow) {
      // Cannot find an appropriate row, create a new one.
      rows.add(OligoLayout(
        oligos: [oligo],
        spaceIndents: [oligo.start],
      ));
    }
  }
  return rows;
}

@Riverpod(
  keepAlive: true,
  dependencies: [
    ViewOligosNotifier,
    SequenceDatabaseNotifier,
  ],
)
class LayoutNotifier extends _$LayoutNotifier {
  @override
  List<OligoLayout> build({required bool forward}) {
    final result = _layoutOligos(ref.watch(viewOligosNotifierProvider.select(
        (viewOligos) =>
            viewOligos.where((oligo) => oligo.forward == forward).toList())));
    if (forward) {
      result
          .sort((a, b) => b.oligos.first.start.compareTo(a.oligos.first.start));
    } else {
      result
          .sort((a, b) => a.oligos.first.start.compareTo(b.oligos.first.start));
    }
    return result;
  }
}

String seqForOligo(
  Ref ref, {
  required String templateId,
  required int start,
  required int end,
  required bool forward,
}) {
  final template =
      ref.read(sequenceDatabaseNotifierProvider).getSequence(templateId)!;
  final data = template.data.substring(start, end);
  if (forward) return data;
  return reverseComplement(data, isRNA: false);
}
