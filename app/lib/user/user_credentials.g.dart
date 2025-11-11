// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_credentials.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(UserCredentialsNotifier)
const userCredentialsNotifierProvider = UserCredentialsNotifierProvider._();

final class UserCredentialsNotifierProvider
    extends $NotifierProvider<UserCredentialsNotifier, UserCredentials?> {
  const UserCredentialsNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'userCredentialsNotifierProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$userCredentialsNotifierHash();

  @$internal
  @override
  UserCredentialsNotifier create() => UserCredentialsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UserCredentials? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UserCredentials?>(value),
    );
  }
}

String _$userCredentialsNotifierHash() =>
    r'e4c3b9bce2bcda80306302b0a736e681b56b601a';

abstract class _$UserCredentialsNotifier extends $Notifier<UserCredentials?> {
  UserCredentials? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<UserCredentials?, UserCredentials?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<UserCredentials?, UserCredentials?>,
        UserCredentials?,
        Object?,
        Object?>;
    element.handleValue(ref, created);
  }
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
