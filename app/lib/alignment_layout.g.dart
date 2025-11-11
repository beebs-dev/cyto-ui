// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alignment_layout.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(alignmentLayout)
const alignmentLayoutProvider = AlignmentLayoutFamily._();

final class AlignmentLayoutProvider extends $FunctionalProvider<
    AsyncValue<AlignmentLayout>,
    AsyncValue<AlignmentLayout>,
    AsyncValue<AlignmentLayout>> with $Provider<AsyncValue<AlignmentLayout>> {
  const AlignmentLayoutProvider._(
      {required AlignmentLayoutFamily super.from,
      required (
        List<String>,
        List<String>, {
        AlignmentDirection direction,
        AlignmentSettings settings,
        SortBy sortBy,
        SortOrder sortOrder,
      })
          super.argument})
      : super(
          retry: null,
          name: r'alignmentLayoutProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$alignmentLayoutHash();

  @override
  String toString() {
    return r'alignmentLayoutProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<AlignmentLayout>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<AlignmentLayout> create(Ref ref) {
    final argument = this.argument as (
      List<String>,
      List<String>, {
      AlignmentDirection direction,
      AlignmentSettings settings,
      SortBy sortBy,
      SortOrder sortOrder,
    });
    return alignmentLayout(
      ref,
      argument.$1,
      argument.$2,
      direction: argument.direction,
      settings: argument.settings,
      sortBy: argument.sortBy,
      sortOrder: argument.sortOrder,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<AlignmentLayout> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<AlignmentLayout>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AlignmentLayoutProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$alignmentLayoutHash() => r'85093984b179098a07558b787663cfcf0020f69c';

final class AlignmentLayoutFamily extends $Family
    with
        $FunctionalFamilyOverride<
            AsyncValue<AlignmentLayout>,
            (
              List<String>,
              List<String>, {
              AlignmentDirection direction,
              AlignmentSettings settings,
              SortBy sortBy,
              SortOrder sortOrder,
            })> {
  const AlignmentLayoutFamily._()
      : super(
          retry: null,
          name: r'alignmentLayoutProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  AlignmentLayoutProvider call(
    List<String> inputA,
    List<String> inputB, {
    required AlignmentDirection direction,
    required AlignmentSettings settings,
    SortBy sortBy = SortBy.id,
    SortOrder sortOrder = SortOrder.ascending,
  }) =>
      AlignmentLayoutProvider._(argument: (
        inputA,
        inputB,
        direction: direction,
        settings: settings,
        sortBy: sortBy,
        sortOrder: sortOrder,
      ), from: this);

  @override
  String toString() => r'alignmentLayoutProvider';
}

@ProviderFor(alignmentNumSections)
const alignmentNumSectionsProvider = AlignmentNumSectionsFamily._();

final class AlignmentNumSectionsProvider extends $FunctionalProvider<
    AsyncValue<int>,
    AsyncValue<int>,
    AsyncValue<int>> with $Provider<AsyncValue<int>> {
  const AlignmentNumSectionsProvider._(
      {required AlignmentNumSectionsFamily super.from,
      required (
        List<String>,
        List<String>, {
        AlignmentDirection direction,
        SortBy sortBy,
        SortOrder sortOrder,
        AlignmentSettings settings,
      })
          super.argument})
      : super(
          retry: null,
          name: r'alignmentNumSectionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$alignmentNumSectionsHash();

  @override
  String toString() {
    return r'alignmentNumSectionsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<int>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<int> create(Ref ref) {
    final argument = this.argument as (
      List<String>,
      List<String>, {
      AlignmentDirection direction,
      SortBy sortBy,
      SortOrder sortOrder,
      AlignmentSettings settings,
    });
    return alignmentNumSections(
      ref,
      argument.$1,
      argument.$2,
      direction: argument.direction,
      sortBy: argument.sortBy,
      sortOrder: argument.sortOrder,
      settings: argument.settings,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<int>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AlignmentNumSectionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$alignmentNumSectionsHash() =>
    r'20c8c2edbb7f49c1fb7e54914b8ab1c57d58d519';

final class AlignmentNumSectionsFamily extends $Family
    with
        $FunctionalFamilyOverride<
            AsyncValue<int>,
            (
              List<String>,
              List<String>, {
              AlignmentDirection direction,
              SortBy sortBy,
              SortOrder sortOrder,
              AlignmentSettings settings,
            })> {
  const AlignmentNumSectionsFamily._()
      : super(
          retry: null,
          name: r'alignmentNumSectionsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  AlignmentNumSectionsProvider call(
    List<String> inputA,
    List<String> inputB, {
    required AlignmentDirection direction,
    required SortBy sortBy,
    required SortOrder sortOrder,
    required AlignmentSettings settings,
  }) =>
      AlignmentNumSectionsProvider._(argument: (
        inputA,
        inputB,
        direction: direction,
        sortBy: sortBy,
        sortOrder: sortOrder,
        settings: settings,
      ), from: this);

  @override
  String toString() => r'alignmentNumSectionsProvider';
}

@ProviderFor(alignmentNumResults)
const alignmentNumResultsProvider = AlignmentNumResultsFamily._();

final class AlignmentNumResultsProvider extends $FunctionalProvider<
    AsyncValue<int>,
    AsyncValue<int>,
    AsyncValue<int>> with $Provider<AsyncValue<int>> {
  const AlignmentNumResultsProvider._(
      {required AlignmentNumResultsFamily super.from,
      required (
        List<String>,
        List<String>, {
        AlignmentDirection direction,
        SortBy sortBy,
        SortOrder sortOrder,
        AlignmentSettings settings,
      })
          super.argument})
      : super(
          retry: null,
          name: r'alignmentNumResultsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$alignmentNumResultsHash();

  @override
  String toString() {
    return r'alignmentNumResultsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<int>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<int> create(Ref ref) {
    final argument = this.argument as (
      List<String>,
      List<String>, {
      AlignmentDirection direction,
      SortBy sortBy,
      SortOrder sortOrder,
      AlignmentSettings settings,
    });
    return alignmentNumResults(
      ref,
      argument.$1,
      argument.$2,
      direction: argument.direction,
      sortBy: argument.sortBy,
      sortOrder: argument.sortOrder,
      settings: argument.settings,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<int>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AlignmentNumResultsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$alignmentNumResultsHash() =>
    r'c1a8ca73c41954b86dbab0e6fa01477f415fb922';

final class AlignmentNumResultsFamily extends $Family
    with
        $FunctionalFamilyOverride<
            AsyncValue<int>,
            (
              List<String>,
              List<String>, {
              AlignmentDirection direction,
              SortBy sortBy,
              SortOrder sortOrder,
              AlignmentSettings settings,
            })> {
  const AlignmentNumResultsFamily._()
      : super(
          retry: null,
          name: r'alignmentNumResultsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  AlignmentNumResultsProvider call(
    List<String> inputA,
    List<String> inputB, {
    required AlignmentDirection direction,
    required SortBy sortBy,
    required SortOrder sortOrder,
    required AlignmentSettings settings,
  }) =>
      AlignmentNumResultsProvider._(argument: (
        inputA,
        inputB,
        direction: direction,
        sortBy: sortBy,
        sortOrder: sortOrder,
        settings: settings,
      ), from: this);

  @override
  String toString() => r'alignmentNumResultsProvider';
}

@ProviderFor(alignmentLayoutSection)
const alignmentLayoutSectionProvider = AlignmentLayoutSectionFamily._();

final class AlignmentLayoutSectionProvider extends $FunctionalProvider<
        AsyncValue<AlignmentLayoutSection>,
        AsyncValue<AlignmentLayoutSection>,
        AsyncValue<AlignmentLayoutSection>>
    with $Provider<AsyncValue<AlignmentLayoutSection>> {
  const AlignmentLayoutSectionProvider._(
      {required AlignmentLayoutSectionFamily super.from,
      required (
        List<String>,
        List<String>, {
        AlignmentDirection direction,
        SortBy sortBy,
        SortOrder sortOrder,
        AlignmentSettings settings,
        int index,
      })
          super.argument})
      : super(
          retry: null,
          name: r'alignmentLayoutSectionProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$alignmentLayoutSectionHash();

  @override
  String toString() {
    return r'alignmentLayoutSectionProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<AlignmentLayoutSection>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<AlignmentLayoutSection> create(Ref ref) {
    final argument = this.argument as (
      List<String>,
      List<String>, {
      AlignmentDirection direction,
      SortBy sortBy,
      SortOrder sortOrder,
      AlignmentSettings settings,
      int index,
    });
    return alignmentLayoutSection(
      ref,
      argument.$1,
      argument.$2,
      direction: argument.direction,
      sortBy: argument.sortBy,
      sortOrder: argument.sortOrder,
      settings: argument.settings,
      index: argument.index,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<AlignmentLayoutSection> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<AlignmentLayoutSection>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AlignmentLayoutSectionProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$alignmentLayoutSectionHash() =>
    r'8b36aa77360958066dae30413de3ad62ce54ddfd';

final class AlignmentLayoutSectionFamily extends $Family
    with
        $FunctionalFamilyOverride<
            AsyncValue<AlignmentLayoutSection>,
            (
              List<String>,
              List<String>, {
              AlignmentDirection direction,
              SortBy sortBy,
              SortOrder sortOrder,
              AlignmentSettings settings,
              int index,
            })> {
  const AlignmentLayoutSectionFamily._()
      : super(
          retry: null,
          name: r'alignmentLayoutSectionProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  AlignmentLayoutSectionProvider call(
    List<String> inputA,
    List<String> inputB, {
    required AlignmentDirection direction,
    required SortBy sortBy,
    required SortOrder sortOrder,
    required AlignmentSettings settings,
    required int index,
  }) =>
      AlignmentLayoutSectionProvider._(argument: (
        inputA,
        inputB,
        direction: direction,
        sortBy: sortBy,
        sortOrder: sortOrder,
        settings: settings,
        index: index,
      ), from: this);

  @override
  String toString() => r'alignmentLayoutSectionProvider';
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
