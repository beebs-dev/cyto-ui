import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/alignment.dart';
import 'package:oligotool/alignment_types.dart';
import 'package:oligotool/api.dart';
import 'package:oligotool/sequence_database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'alignment_layout.g.dart';

class AlignmentLayoutResult {
  AlignmentResult analysis;
  Sequence second;
  int offset;

  AlignmentLayoutResult({
    required this.analysis,
    required this.second,
    required this.offset,
  });
}

class AlignmentLayoutSection {
  Sequence first;
  List<AlignmentLayoutResult> results;
  int maxIndent;

  AlignmentLayoutSection({
    required this.first,
    required this.results,
    required this.maxIndent,
  });
}

class AlignmentLayout {
  final int maxIndent;
  final List<AlignmentLayoutSection> sections;

  AlignmentLayout({required this.maxIndent, required this.sections});
}

enum SortBy {
  id,
  score;

  @override
  String toString() {
    switch (this) {
      case SortBy.id:
        return 'ID';
      case SortBy.score:
        return 'Score';
    }
  }
}

enum SortOrder {
  ascending,
  descending;

  @override
  String toString() {
    switch (this) {
      case SortOrder.ascending:
        return 'Ascending';
      case SortOrder.descending:
        return 'Descending';
    }
  }
}

AlignmentLayout layoutById(
  Ref ref,
  NeedleOutput value, {
  required SortOrder sortOrder,
}) {
  final forward = <String, Map<String, AlignmentResult>>{};
  final backward = <String, Map<String, AlignmentResult>>{};
  final used = <String>{};
  value.forward?.forEach((result) => result.alignments.forEach((k, v) {
        if (forward.containsKey(k)) {
          forward[k]!.addAll(v);
        } else {
          forward[k] = {...v};
        }
        used.add(k);
      }));
  value.backward?.forEach((result) => result.alignments.forEach((k, v) {
        if (backward.containsKey(k)) {
          backward[k]!.addAll(v);
        } else {
          backward[k] = {...v};
        }
        used.add(k);
      }));
  final rootIds = used.toList();
  if (sortOrder == SortOrder.ascending) {
    rootIds.sort((a, b) => a.compareTo(b));
  } else {
    rootIds.sort((a, b) => b.compareTo(a));
  }
  final sections = rootIds.map((id) {
    final first = ref.watch(
        sequenceDatabaseNotifierProvider.select((db) => db.getSequence(id)))!;
    final f = forward[id] ?? {};
    final b = backward[id] ?? {};
    var maxIndent = 0;
    final results = [
      ...f.keys.map((id) {
        final analysis = f[id]!;
        final offset = analysis.a.data.split('').indexWhere((c) => c != '-') +
            analysis.a.offset -
            1;
        maxIndent = max(maxIndent, offset);
        return AlignmentLayoutResult(
          analysis: analysis,
          second: ref.watch(sequenceDatabaseNotifierProvider
              .select((db) => db.getSequence(id)))!,
          offset: offset,
        );
      }),
      ...b.keys.map((id) {
        final analysis = b[id]!;
        final offset = analysis.a.data.split('').indexWhere((c) => c != '-') +
            analysis.a.offset -
            1;
        maxIndent = max(maxIndent, offset);
        return AlignmentLayoutResult(
          analysis: analysis,
          second: ref.watch(sequenceDatabaseNotifierProvider
              .select((db) => db.getSequence(id)))!,
          offset: offset,
        );
      }),
    ]..sort((a, b) {
        var i = b.analysis.score.compareTo(a.analysis.score);
        if (i != 0) return i;
        return a.analysis.b.id.compareTo(b.analysis.b.id);
      });
    return AlignmentLayoutSection(
      first: first,
      maxIndent: maxIndent,
      results: results,
    );
  }).toList();
  return AlignmentLayout(
    maxIndent: 0,
    sections: sections,
  );
}

AlignmentLayout layoutByScore(
  Ref ref,
  NeedleOutput value, {
  required SortOrder sortOrder,
}) {
  final List<AlignmentResult> allEntries = [
    ...(value.forward
            ?.map((r) => r.alignments.values.map((v) => v.values))
            .expand((e) => e.expand((v) => v)) ??
        []),
    ...(value.backward
            ?.map((r) => r.alignments.values.map((v) => v.values))
            .expand((e) => e.expand((v) => v)) ??
        []),
  ];
  if (sortOrder == SortOrder.ascending) {
    allEntries.sort((a, b) {
      var i = a.score.compareTo(b.score);
      if (i != 0) return i;
      i = a.a.id.compareTo(b.a.id);
      if (i != 0) return i;
      return a.b.id.compareTo(b.b.id);
    });
  } else {
    allEntries.sort((a, b) {
      var i = b.score.compareTo(a.score);
      if (i != 0) return i;
      i = a.a.id.compareTo(b.a.id);
      if (i != 0) return i;
      return a.b.id.compareTo(b.b.id);
    });
  }
  final sections = <AlignmentLayoutSection>[];
  AlignmentLayoutSection? currentSection;
  for (final entry in allEntries) {
    final offset =
        entry.a.data.split('').indexWhere((c) => c != '-') + entry.a.offset - 1;
    final result = AlignmentLayoutResult(
      analysis: entry,
      second: ref.watch(sequenceDatabaseNotifierProvider
          .select((db) => db.getSequence(entry.b.id)))!,
      offset: offset,
    );
    if (currentSection?.first.id == entry.a.id) {
      // Add it to the existing section, results are adjacent.
      currentSection!
        ..maxIndent = max(currentSection.maxIndent, offset)
        ..results.add(result);
    } else {
      // Start a new section, new first sequence.
      sections.add(AlignmentLayoutSection(
        maxIndent: offset,
        first: ref.watch(sequenceDatabaseNotifierProvider
            .select((db) => db.getSequence(entry.a.id)))!,
        results: [result],
      ));
      currentSection = sections.last;
    }
  }
  return AlignmentLayout(
    maxIndent: sections.fold(0, (p, c) => max(p, c.maxIndent)),
    sections: sections,
  );
}

AlignmentLayout doLayout(
  Ref ref,
  NeedleOutput value, {
  required SortBy sortBy,
  required SortOrder sortOrder,
}) {
  switch (sortBy) {
    case SortBy.id:
      return layoutById(ref, value, sortOrder: sortOrder);
    case SortBy.score:
      return layoutByScore(ref, value, sortOrder: sortOrder);
  }
}

@riverpod
AsyncValue<AlignmentLayout> alignmentLayout(
  Ref ref,
  List<String> inputA,
  List<String> inputB, {
  required AlignmentDirection direction,
  required AlignmentSettings settings,
  SortBy sortBy = SortBy.id,
  SortOrder sortOrder = SortOrder.ascending,
}) =>
    ref
        .watch(calcAlignmentsProvider(
          inputA,
          inputB,
          direction: direction,
          settings: settings,
        ))
        .when(
          data: (value) => AsyncValue.data(
              doLayout(ref, value, sortBy: sortBy, sortOrder: sortOrder)),
          error: AsyncError.new,
          loading: AsyncValue.loading,
        );

@riverpod
AsyncValue<int> alignmentNumSections(
  Ref ref,
  List<String> inputA,
  List<String> inputB, {
  required AlignmentDirection direction,
  required SortBy sortBy,
  required SortOrder sortOrder,
  required AlignmentSettings settings,
}) =>
    ref.watch(alignmentLayoutProvider(
      inputA,
      inputB,
      direction: direction,
      sortBy: sortBy,
      sortOrder: sortOrder,
      settings: settings,
    ).select((layout) => layout.when(
          data: (value) => AsyncValue.data(value.sections.length),
          error: AsyncError.new,
          loading: AsyncValue.loading,
        )));

@riverpod
AsyncValue<int> alignmentNumResults(
  Ref ref,
  List<String> inputA,
  List<String> inputB, {
  required AlignmentDirection direction,
  required SortBy sortBy,
  required SortOrder sortOrder,
  required AlignmentSettings settings,
}) =>
    ref.watch(alignmentLayoutProvider(
      inputA,
      inputB,
      direction: direction,
      sortBy: sortBy,
      sortOrder: sortOrder,
      settings: settings,
    ).select((layout) => layout.when(
          data: (value) => AsyncValue.data(
              value.sections.fold(0, (p, c) => p + c.results.length)),
          error: AsyncError.new,
          loading: AsyncValue.loading,
        )));

@riverpod
AsyncValue<AlignmentLayoutSection> alignmentLayoutSection(
  Ref ref,
  List<String> inputA,
  List<String> inputB, {
  required AlignmentDirection direction,
  required SortBy sortBy,
  required SortOrder sortOrder,
  required AlignmentSettings settings,
  required int index,
}) =>
    ref.watch(alignmentLayoutProvider(
      inputA,
      inputB,
      direction: direction,
      sortBy: sortBy,
      sortOrder: sortOrder,
      settings: settings,
    ).select((layout) => layout.when(
          data: (value) => AsyncValue.data(value.sections[index]),
          error: AsyncError.new,
          loading: AsyncValue.loading,
        )));
