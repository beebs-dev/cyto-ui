import 'dart:convert';

import 'package:convert/convert.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oligotool/api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:hash/hash.dart';

part 'sequence_database.g.dart';

int countSequences(String input) {
  return parseSequences(input).length;
}

String processComplement(String input) =>
    parseSequences(input).map((seq) => seq.complement.fasta).join('\n\n');

String processReverse(String input) =>
    parseSequences(input).map((seq) => seq.reversed.fasta).join('\n\n');

List<Sequence> parseSequences(String input) {
  final result = <Sequence>[];
  String? pendingName;
  String pendingBody = '';
  final lines = input
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty);
  for (var line in lines) {
    if (line[0] != '>' && line[0] != ';') {
      // Grow the body of the current sequence
      pendingBody += line.toUpperCase();
      continue;
    }
    pendingName ??= 'UnnamedSequence${result.length + 1}';
    // We have a complete sequence, add it to the result
    if (pendingBody.isNotEmpty) {
      final space = pendingName.indexOf(r' |\t');
      String id = pendingName;
      String description = '';
      if (space != -1) {
        id = pendingName.substring(0, space);
        description = pendingName.substring(space + 1);
      }
      result.add(Sequence(
        id: id,
        type: SequenceType.dna,
        data: pendingBody,
        timestamp: DateTime.now(),
        description: description,
      ));
    }
    pendingName = line.substring(1).trim();
    pendingBody = '';
  }
  if (pendingBody.isNotEmpty) {
    // Add the last sequence if it exists, which is likely the case
    // because > indicates a new sequence.
    pendingName ??= 'UnnamedSequence${result.length + 1}';
    final space = pendingName.indexOf(r' |\t');
    String id = pendingName;
    String description = '';
    if (space != -1) {
      id = pendingName.substring(0, space);
      description = pendingName.substring(space + 1);
    }
    result.add(Sequence(
      id: id,
      type: SequenceType.dna,
      data: pendingBody,
      timestamp: DateTime.now(),
      description: description,
    ));
  }
  return result;
}

Future<SequenceDb> loadDbBase() async {
  final dbJson = await FlutterSecureStorage().read(key: 'db');
  if (dbJson == null) return SequenceDb();
  return SequenceDb.fromJson(jsonDecode(dbJson));
}

@riverpod
Future<SequenceDb> loadDb(Ref ref) async {
  return await loadDbBase();
}

Future<void> saveDb(SequenceDb db) async {
  await FlutterSecureStorage().write(key: 'db', value: jsonEncode(db.toJson()));
}

class SequenceDb {
  final List<Sequence> sequences;

  final Map<String, SequenceDb> children;

  SequenceDb({
    this.sequences = const [],
    this.children = const {},
  });

  String? _hash;

  String get hash {
    if (_hash != null) return _hash!;
    final md5 = MD5();
    // Note: sequences should ALWAYS be sorted. This is more of
    // a sanity check to ensure that the hash is 100% consistent
    // and we don't want an unnecessary alloc.
    sequences.sort((a, b) => a.id.compareTo(b.id));
    md5.update([sequences.length]);
    for (var seq in sequences) {
      md5.update(seq.hash.codeUnits);
    }
    md5.update([children.length]);
    final sortedChildren = children.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    for (var child in sortedChildren) {
      md5.update(child.key.codeUnits);
      md5.update(child.value.hash.codeUnits);
    }
    final value = hex.encode(md5.digest());
    _hash = value;
    return value;
  }

  @override
  int get hashCode {
    return hash.hashCode;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SequenceDb) return false;
    return hash == other.hash;
  }

  factory SequenceDb.empty() {
    return SequenceDb(sequences: [], children: {});
  }

  factory SequenceDb.fromJson(Map<String, dynamic> json) {
    return SequenceDb(
      sequences: ((json['sequences'] as List<dynamic>?)
              ?.map((e) => Sequence.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [])
        ..sort((a, b) => a.id.compareTo(b.id)),
      children: (json['children'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(
              key,
              SequenceDb.fromJson(value as Map<String, dynamic>),
            ),
          ) ??
          <String, SequenceDb>{},
    );
  }

  Map<String, dynamic> toJson() => {
        'sequences': sequences.map((e) => e.toJson()).toList(),
        'children': children.map((key, value) => MapEntry(key, value.toJson())),
      };

  List<Sequence> _resolveChild(String id, List<String> parts) {
    final child = children[parts.first];
    if (child == null) return [];
    if (parts.length == 1) {
      return child.flattened();
    }
    return child._resolveChild(id, parts.sublist(1));
  }

  List<Sequence> resolve(String id) {
    if (!id.endsWith('/')) {
      final seq = getSequence(id);
      if (seq == null) return [];
      return [seq];
    }
    id = id.substring(0, id.length - 1);
    return _resolveChild(id, id.split('/'));
  }

  SequenceDb _addSequenceRecursive(List<String> parts, Sequence seq) {
    if (parts.length == 1) {
      // Terminal branch
      final i = sequences.indexWhere((s) => s.id == seq.id);
      if (i == -1) {
        return SequenceDb(
          sequences: [...sequences, seq]..sort((a, b) => a.id.compareTo(b.id)),
          children: children,
        );
      }
      final existing = sequences[i];
      if (seq.timestamp.isBefore(existing.timestamp)) {
        // Ignore old data. Possibly a race condition over the network.
        print('Warning: Ignoring old sequence data for ${seq.id}');
        return this;
      }
      if (seq.hash == existing.hash) return this;
      print('Overwriting sequence ${seq.id}');
      print('  Old timestamp: ${existing.timestamp.toIso8601String()}');
      print('  New timestamp: ${seq.timestamp.toIso8601String()}');
      return SequenceDb(
        sequences: [
          ...sequences.sublist(0, i),
          seq,
          ...sequences.sublist(i + 1),
        ],
        children: children,
      );
    }
    if (!children.containsKey(parts.first)) return this;
    final newChildren = Map<String, SequenceDb>.from(children);
    final original = newChildren[parts.first]!;
    final modified = original._addSequenceRecursive(parts.sublist(1), seq);
    if (original.hash == modified.hash) return this;
    newChildren[parts.first] = modified;
    return SequenceDb(sequences: sequences, children: newChildren);
  }

  SequenceDb addSequence(Sequence seq) {
    return _addSequenceRecursive(seq.id.split('/'), seq);
  }

  SequenceDb addSequences(List<Sequence> seqs) =>
      seqs.fold(this, (p, seq) => p.addSequence(seq));

  SequenceDb deleteSequences(List<String> ids) =>
      ids.fold(this, (p, id) => p.deleteByPath(id));

  SequenceDb? getChild(String name) {
    if (name.endsWith('/')) {
      // If the name ends with a slash, we assume it's a directory
      name = name.substring(0, name.length - 1);
    }
    return _getChildRecursive(name.split('/'), name);
  }

  SequenceDb? _getChildRecursive(List<String> parts, String id) {
    if (parts.length == 1) {
      return children[parts.first];
    }
    return children[parts.first]?._getChildRecursive(parts.sublist(1), id);
  }

  Sequence? getSequence(String name) {
    return _getSequenceRecursive(name.split('/'), name);
  }

  Sequence? _getSequenceRecursive(List<String> parts, String id) {
    if (parts.length == 1) {
      final i = sequences.indexWhere((s) => s.id == id);
      return i == -1 ? null : sequences[i];
    }
    return children[parts.first]?._getSequenceRecursive(parts.sublist(1), id);
  }

  int countSequences() =>
      sequences.length +
      children.values.fold(0, (sum, child) => sum + child.countSequences());

  SequenceDb _deleteByPathBase(String target, List<String> parts) {
    if (parts.length == 1) {
      // Terminal branch, delete whatever it is.
      final i = sequences.indexWhere((s) => s.id == target);
      if (i != -1) {
        // Prioritize deleting a sequence with the given name.
        return SequenceDb(
          sequences: [
            ...sequences.sublist(0, i),
            ...sequences.sublist(i + 1),
          ],
          children: children,
        );
      }
      // Perhaps it is a folder?
      if (children.containsKey(parts.first)) {
        final newChildren = Map<String, SequenceDb>.from(children);
        newChildren.remove(parts.first);
        return SequenceDb(sequences: sequences, children: newChildren);
      }
      // Nothing to delete, return as is.
      return this;
    }
    if (!children.containsKey(parts.first)) {
      // No such child, nothing to delete
      return this;
    }
    final newChildren = Map<String, SequenceDb>.from(children);
    final original = newChildren[parts.first]!;
    final modified = original._deleteByPathBase(target, parts.sublist(1));
    if (original.hash == modified.hash) return this;
    newChildren[parts.first] = modified;
    return SequenceDb(sequences: sequences, children: newChildren);
  }

  SequenceDb deleteByPath(String fullPath) {
    return _deleteByPathBase(fullPath, fullPath.split('/'));
  }

  List<Sequence> flattened() {
    final result = <Sequence>[];
    for (final seq in sequences) {
      result.add(seq);
    }
    for (final child in children.values) {
      result.addAll(child.flattened());
    }
    return result;
  }

  SequenceDb _unflattenRecursive() {
    final newChildren = <String, SequenceDb>{};
    final newSequences = <Sequence>[];
    for (final seq in sequences) {
      final parts = seq.id.split('/');
      if (parts.length == 1) {
        // This is a top-level sequence, add it directly.
        newSequences.add(seq);
        continue;
      }
      // This is a nested sequence, add it to the appropriate child.
      newChildren[parts.first] = (newChildren[parts.first] ?? SequenceDb())
          ._addSequenceRecursive(parts.sublist(1), seq);
    }
    newSequences.sort((a, b) => a.id.compareTo(b.id));
    return SequenceDb(children: newChildren, sequences: newSequences);
  }

  SequenceDb unflatten() {
    return _unflattenRecursive();
  }
}

class SequenceDbCache {
  static SequenceDbCache? _instance;

  SequenceDb db;

  static SequenceDbCache get instance {
    _instance ??= SequenceDbCache._(SequenceDb.empty());
    return _instance!;
  }

  SequenceDbCache._(this.db);
}

@Riverpod(keepAlive: true)
class SequenceDatabaseNotifier extends _$SequenceDatabaseNotifier {
  SequenceDatabaseNotifier();

  @override
  SequenceDb build() {
    return SequenceDbCache.instance.db;
  }

  Future<void> load({required BuildContext context, bool retry = false}) async {
    SequenceDbCache.instance.db = await wrapRetry(
        ref: ref,
        context: context,
        f: (creds) async {
          return await listSequencesBase(creds);
        });
    ref.invalidateSelf();
  }

  void addSequenceLocal(Sequence seq) {
    final original = SequenceDbCache.instance.db;
    final modified = original.addSequence(seq);
    if (modified.hash == original.hash) return;
    SequenceDbCache.instance.db = modified;
    ref.invalidateSelf();
  }

  void addSequencesLocal(List<Sequence> seqs) {
    final original = SequenceDbCache.instance.db;
    final modified = original.addSequences(seqs);
    if (modified.hash == original.hash) return;
    SequenceDbCache.instance.db = modified;
    ref.invalidateSelf();
  }

  /// Will overwrite existing sequences with the same name.
  Future<void> addSequences(
    List<Sequence> seqs, {
    required BuildContext context,
    List<String>? deleteIds,
  }) async {
    var original = SequenceDbCache.instance.db;
    var modified = original.addSequences(seqs);
    if (deleteIds?.isNotEmpty == true) {
      modified = modified.deleteSequences(deleteIds!);
    }
    if (modified.hash == original.hash) return;
    SequenceDbCache.instance.db = modified;
    ref.invalidateSelf();
    print('Creating ${seqs.length} sequences');
    await wrapRetry(
        ref: ref,
        context: context,
        f: (creds) async {
          await createSequences(
            seqs: seqs,
            creds: creds,
            deleteIds: deleteIds,
          );
        });
  }

  bool removeSequenceLocal(String id) {
    final original = SequenceDbCache.instance.db;
    final modified = original.deleteByPath(id);
    if (modified.hash == original.hash) return false;
    SequenceDbCache.instance.db = modified;
    ref.invalidateSelf();
    return true;
  }

  bool removeSequencesLocal(List<String> ids) {
    final original = SequenceDbCache.instance.db;
    final modified = ids.fold(original, (p, c) => p.deleteByPath(c));
    if (modified.hash == original.hash) return false;
    SequenceDbCache.instance.db = modified;
    ref.invalidateSelf();
    return true;
  }

  Future<void> removeSequence(String id,
      {required BuildContext context}) async {
    if (!removeSequenceLocal(id)) return;
    await wrapRetry(
        ref: ref,
        context: context,
        f: (creds) async {
          await deleteSequence(creds: creds, id: id);
        });
  }

  Future<void> removeSequences(List<String> ids,
      {required BuildContext context}) async {
    if (!ids.map(removeSequenceLocal).fold(false, (p, c) => p || c)) {
      return;
    }
    await wrapRetry(
        ref: ref,
        context: context,
        f: (creds) async {
          await deleteSequences(creds: creds, ids: ids);
        });
  }
}
