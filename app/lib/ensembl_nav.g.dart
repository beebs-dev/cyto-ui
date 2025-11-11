// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ensembl_nav.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(searchWithSettings)
const searchWithSettingsProvider = SearchWithSettingsProvider._();

final class SearchWithSettingsProvider extends $FunctionalProvider<
        AsyncValue<List<ensembl.Entity>>,
        AsyncValue<List<ensembl.Entity>>,
        AsyncValue<List<ensembl.Entity>>>
    with $Provider<AsyncValue<List<ensembl.Entity>>> {
  const SearchWithSettingsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'searchWithSettingsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$searchWithSettingsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ensembl.Entity>>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<List<ensembl.Entity>> create(Ref ref) {
    return searchWithSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ensembl.Entity>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<List<ensembl.Entity>>>(value),
    );
  }
}

String _$searchWithSettingsHash() =>
    r'b1c538c1bdd829f1d7ab74dc41cebbd8803af442';

@ProviderFor(EnsemblNavNotifier)
const ensemblNavNotifierProvider = EnsemblNavNotifierProvider._();

final class EnsemblNavNotifierProvider
    extends $NotifierProvider<EnsemblNavNotifier, EnsemblNav> {
  const EnsemblNavNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'ensemblNavNotifierProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$ensemblNavNotifierHash();

  @$internal
  @override
  EnsemblNavNotifier create() => EnsemblNavNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EnsemblNav value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EnsemblNav>(value),
    );
  }
}

String _$ensemblNavNotifierHash() =>
    r'668258171e6640789e73e02eca21e76813945520';

abstract class _$EnsemblNavNotifier extends $Notifier<EnsemblNav> {
  EnsemblNav build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<EnsemblNav, EnsemblNav>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<EnsemblNav, EnsemblNav>, EnsemblNav, Object?, Object?>;
    element.handleValue(ref, created);
  }
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
