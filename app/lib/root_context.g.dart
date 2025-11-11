// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'root_context.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(RootContext)
const rootContextProvider = RootContextProvider._();

final class RootContextProvider
    extends $NotifierProvider<RootContext, BuildContext?> {
  const RootContextProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'rootContextProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$rootContextHash();

  @$internal
  @override
  RootContext create() => RootContext();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BuildContext? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BuildContext?>(value),
    );
  }
}

String _$rootContextHash() => r'679ef1f6d3a9cfbc39e024897c30f3e918271ae0';

abstract class _$RootContext extends $Notifier<BuildContext?> {
  BuildContext? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<BuildContext?, BuildContext?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<BuildContext?, BuildContext?>,
        BuildContext?,
        Object?,
        Object?>;
    element.handleValue(ref, created);
  }
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
