// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_options.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(AppOptionsNotifier)
const appOptionsNotifierProvider = AppOptionsNotifierProvider._();

final class AppOptionsNotifierProvider
    extends $NotifierProvider<AppOptionsNotifier, AppOptions> {
  const AppOptionsNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'appOptionsNotifierProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$appOptionsNotifierHash();

  @$internal
  @override
  AppOptionsNotifier create() => AppOptionsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppOptions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppOptions>(value),
    );
  }
}

String _$appOptionsNotifierHash() =>
    r'afca59bef0296937b21276158893a243d00cc4e0';

abstract class _$AppOptionsNotifier extends $Notifier<AppOptions> {
  AppOptions build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AppOptions, AppOptions>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AppOptions, AppOptions>, AppOptions, Object?, Object?>;
    element.handleValue(ref, created);
  }
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
