// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sequence_database.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(loadDb)
const loadDbProvider = LoadDbProvider._();

final class LoadDbProvider extends $FunctionalProvider<AsyncValue<SequenceDb>,
        SequenceDb, FutureOr<SequenceDb>>
    with $FutureModifier<SequenceDb>, $FutureProvider<SequenceDb> {
  const LoadDbProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'loadDbProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$loadDbHash();

  @$internal
  @override
  $FutureProviderElement<SequenceDb> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<SequenceDb> create(Ref ref) {
    return loadDb(ref);
  }
}

String _$loadDbHash() => r'55bdc1ea672818e88effb6689d88b3f7895316e2';

@ProviderFor(SequenceDatabaseNotifier)
const sequenceDatabaseNotifierProvider = SequenceDatabaseNotifierProvider._();

final class SequenceDatabaseNotifierProvider
    extends $NotifierProvider<SequenceDatabaseNotifier, SequenceDb> {
  const SequenceDatabaseNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'sequenceDatabaseNotifierProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$sequenceDatabaseNotifierHash();

  @$internal
  @override
  SequenceDatabaseNotifier create() => SequenceDatabaseNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SequenceDb value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SequenceDb>(value),
    );
  }
}

String _$sequenceDatabaseNotifierHash() =>
    r'33d16fb2088b1cd496bbbb5adabbe59dad8ee64e';

abstract class _$SequenceDatabaseNotifier extends $Notifier<SequenceDb> {
  SequenceDb build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<SequenceDb, SequenceDb>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<SequenceDb, SequenceDb>, SequenceDb, Object?, Object?>;
    element.handleValue(ref, created);
  }
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
