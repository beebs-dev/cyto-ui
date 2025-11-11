import 'package:freezed_annotation/freezed_annotation.dart';

part 'alignment_types.freezed.dart';

@freezed
@JsonSerializable()
class AlignmentSequence with _$AlignmentSequence {
  const AlignmentSequence({
    required this.id,
    required this.start,
    required this.end,
    required this.offset,
    required this.data,
  });

  @override
  final String id;

  @override
  final int start;

  @override
  final int end;

  @override
  final int offset;

  @override
  final String data;

  factory AlignmentSequence.fromJson(Map<String, Object?> json) =>
      AlignmentSequence(
        id: json['i'] as String,
        start: json['s'] as int,
        end: json['e'] as int,
        offset: json['o'] as int,
        data: json['d'] as String,
      );
}

@freezed
@JsonSerializable()
class AlignmentResult with _$AlignmentResult {
  const AlignmentResult({
    required this.a,
    required this.b,
    required this.identity,
    required this.similarity,
    required this.gaps,
    required this.score,
    required this.data,
    required this.dataOffset,
    required this.forward,
  });

  @override
  final AlignmentSequence a;

  @override
  final AlignmentSequence b;

  @override
  final int identity;

  @override
  final int similarity;

  @override
  final int gaps;

  @override
  final double score;

  @override
  final String data;

  @override
  final int dataOffset;

  @override
  final bool forward;

  factory AlignmentResult.fromJson(Map<String, Object?> json) =>
      AlignmentResult(
        a: AlignmentSequence.fromJson(json['a'] as Map<String, dynamic>),
        b: AlignmentSequence.fromJson(json['b'] as Map<String, dynamic>),
        identity: json['i'] as int,
        similarity: json['m'] as int,
        gaps: json['g'] as int,
        score: (json['c'] as num).toDouble(),
        data: json['d'] as String,
        dataOffset: json['o'] as int,
        forward: json['f'] as bool,
      );
}

@freezed
@JsonSerializable()
class NeedleResult with _$NeedleResult {
  const NeedleResult({
    required this.alignments,
    this.stdout,
    this.stderr,
  });

  @override
  final Map<String, Map<String, AlignmentResult>> alignments;

  @override
  final String? stdout;

  @override
  final String? stderr;

  factory NeedleResult.fromJson(Map<String, Object?> json) => NeedleResult(
        alignments: (json['a'] as Map<String, dynamic>).map((k, v) => MapEntry(
            k,
            (v as Map<String, dynamic>).map((l, w) => MapEntry(
                l, AlignmentResult.fromJson(w as Map<String, dynamic>))))),
        stdout: json['o'] as String?,
        stderr: json['e'] as String?,
      );
}

@freezed
@JsonSerializable()
class NeedleOutput with _$NeedleOutput {
  const NeedleOutput({
    required this.args,
    this.forward,
    this.backward,
  });

  @override
  final List<String> args;

  @override
  final List<NeedleResult>? forward;

  @override
  final List<NeedleResult>? backward;

  factory NeedleOutput.fromJson(Map<String, Object?> json) => NeedleOutput(
        args: (json['a'] as List<dynamic>).map((e) => e as String).toList(),
        forward: (json['f'] as List<dynamic>?)
            ?.map((e) => NeedleResult.fromJson(e as Map<String, dynamic>))
            .toList(),
        backward: (json['b'] as List<dynamic>?)
            ?.map((e) => NeedleResult.fromJson(e as Map<String, dynamic>))
            .toList(),
        //forward: json['forward'] != null
        //    ? NeedleResult.fromJson(json['forward'] as Map<String, Object?>)
        //    : null,
        //backward: json['backward'] != null
        //    ? NeedleResult.fromJson(json['backward'] as Map<String, Object?>)
        //    : null,
      );
}
