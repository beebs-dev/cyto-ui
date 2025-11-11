// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alignment.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(calcAlignments)
const calcAlignmentsProvider = CalcAlignmentsFamily._();

final class CalcAlignmentsProvider extends $FunctionalProvider<
        AsyncValue<NeedleOutput>, NeedleOutput, FutureOr<NeedleOutput>>
    with $FutureModifier<NeedleOutput>, $FutureProvider<NeedleOutput> {
  const CalcAlignmentsProvider._(
      {required CalcAlignmentsFamily super.from,
      required (
        List<String>,
        List<String>, {
        AlignmentDirection direction,
        AlignmentSettings settings,
      })
          super.argument})
      : super(
          retry: null,
          name: r'calcAlignmentsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$calcAlignmentsHash();

  @override
  String toString() {
    return r'calcAlignmentsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<NeedleOutput> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<NeedleOutput> create(Ref ref) {
    final argument = this.argument as (
      List<String>,
      List<String>, {
      AlignmentDirection direction,
      AlignmentSettings settings,
    });
    return calcAlignments(
      ref,
      argument.$1,
      argument.$2,
      direction: argument.direction,
      settings: argument.settings,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CalcAlignmentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$calcAlignmentsHash() => r'4a034dd83c2dcbdb0b957d8a5abaed262f18ed3c';

final class CalcAlignmentsFamily extends $Family
    with
        $FunctionalFamilyOverride<
            FutureOr<NeedleOutput>,
            (
              List<String>,
              List<String>, {
              AlignmentDirection direction,
              AlignmentSettings settings,
            })> {
  const CalcAlignmentsFamily._()
      : super(
          retry: null,
          name: r'calcAlignmentsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  CalcAlignmentsProvider call(
    List<String> inputA,
    List<String> inputB, {
    AlignmentDirection direction = AlignmentDirection.both,
    required AlignmentSettings settings,
  }) =>
      CalcAlignmentsProvider._(argument: (
        inputA,
        inputB,
        direction: direction,
        settings: settings,
      ), from: this);

  @override
  String toString() => r'calcAlignmentsProvider';
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
