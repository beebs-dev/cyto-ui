import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:oligotool/api.dart';
import 'package:oligotool/root_context.dart';
import 'package:oligotool/sequence_database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'alignment_types.dart';

part 'alignment.g.dart';

class AlignmentSettings {
  final double gapOpen;
  final double gapExtend;
  final double endOpen;
  final double endExtend;

  AlignmentSettings({
    this.gapOpen = 10.0,
    this.gapExtend = 0.5,
    this.endOpen = 10.0,
    this.endExtend = 0.5,
  });

  Map<String, dynamic> toJson() {
    return {
      'go': gapOpen,
      'ge': gapExtend,
      'eo': endOpen,
      'ee': endExtend,
    };
  }

  factory AlignmentSettings.fromJson(Map<String, dynamic> json) {
    return AlignmentSettings(
      gapOpen: (json['go'] as num).toDouble(),
      gapExtend: (json['ge'] as num).toDouble(),
      endOpen: (json['eo'] as num).toDouble(),
      endExtend: (json['ee'] as num).toDouble(),
    );
  }

  AlignmentSettings copyWith({
    double? gapOpen,
    double? gapExtend,
    double? endOpen,
    double? endExtend,
  }) =>
      AlignmentSettings(
        gapOpen: gapOpen ?? this.gapOpen,
        gapExtend: gapExtend ?? this.gapExtend,
        endOpen: endOpen ?? this.endOpen,
        endExtend: endExtend ?? this.endExtend,
      );

  @override
  String toString() {
    return 'AlignmentSettings(gapOpen: $gapOpen, gapExtend: $gapExtend, endOpen: $endOpen, endExtend: $endExtend)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    return other is AlignmentSettings &&
        other.gapOpen == gapOpen &&
        other.gapExtend == gapExtend &&
        other.endOpen == endOpen &&
        other.endExtend == endExtend;
  }

  @override
  int get hashCode =>
      gapOpen.hashCode ^
      gapExtend.hashCode ^
      endOpen.hashCode ^
      endExtend.hashCode;
}

enum AlignmentDirection {
  forward,
  backward,
  both;

  static AlignmentDirection fromBool(
      {required bool forward, required bool backward}) {
    if (forward == backward) {
      return AlignmentDirection.both;
    } else if (forward) {
      return AlignmentDirection.forward;
    }
    return AlignmentDirection.backward;
  }

  /// Convert to string
  @override
  String toString() {
    switch (this) {
      case AlignmentDirection.forward:
        return 'forward';
      case AlignmentDirection.backward:
        return 'backward';
      case AlignmentDirection.both:
        return 'both';
    }
  }

  /// Convert from string
  static AlignmentDirection fromString(String str) {
    switch (str) {
      case 'forward':
        return AlignmentDirection.forward;
      case 'backward':
        return AlignmentDirection.backward;
      case 'both':
        return AlignmentDirection.both;
      default:
        throw ArgumentError('Unknown alignment direction: $str');
    }
  }
}

@riverpod
Future<NeedleOutput> calcAlignments(
  Ref ref,
  List<String> inputA,
  List<String> inputB, {
  AlignmentDirection direction = AlignmentDirection.both,
  required AlignmentSettings settings,
}) async {
  ref.watch(sequenceDatabaseNotifierProvider.select(
    (db) => [
      ...inputA.map((s) => db.getSequence(s)),
      ...inputB.map((s) => db.getSequence(s)),
    ],
  ));
  final link = ref.keepAlive();
  Timer? timer;
  ref
    ..onDispose(() => timer?.cancel())
    ..onCancel(() => timer = Timer(const Duration(seconds: 5), () {
          //print('disposing of alignment analysis');
          link.close();
        }))
    ..onResume(() => timer?.cancel());
  return await wrapRetry(
    ref: ref,
    context: ref.read(rootContextProvider),
    retry: true,
    f: (creds) async {
      final resp = await http.post(
        Uri.parse('https://aa-api.beebs.dev/align'),
        headers: {
          'Content-Type': 'application/json',
          'AccessToken': creds.accessToken,
        },
        encoding: utf8,
        body: jsonEncode({
          'gapopen': settings.gapOpen,
          'gapextend': settings.gapExtend,
          'endopen': settings.endOpen,
          'endextend': settings.endExtend,
          'inputA': inputA,
          'inputB': inputB,
          'direction': direction.toString(),
        }),
      );
      if (resp.statusCode == 401) {
        throw InvalidCredentialsError();
      }
      if (resp.statusCode != 200) {
        throw Exception('backend: ${resp.statusCode}: ${resp.body}');
      }
      //NeedleOutput.fromJson(jsonDecode(resp.body)).forward!.asMap().map((key, value) => MapEntry(key,value.alignments.entries.map((v) => MapEntry(v.key,v.value.entries.where((entry) =>entry.value.idA == 'lpcr/Gm17168-318' &&entry.value.idB == 'lpcr/NewOligo-8').toList())).where((v) => v.value.isNotEmpty).toList())).entries.where((v) => v.value.isNotEmpty).toList();
      return NeedleOutput.fromJson(jsonDecode(resp.body));
    },
  );
}
