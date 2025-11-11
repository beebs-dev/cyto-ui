// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(SessionNotifier)
const sessionNotifierProvider = SessionNotifierProvider._();

final class SessionNotifierProvider
    extends $NotifierProvider<SessionNotifier, Session> {
  const SessionNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'sessionNotifierProvider',
          isAutoDispose: false,
          dependencies: const <ProviderOrFamily>[
            sequenceDatabaseNotifierProvider,
            layoutNotifierProvider,
            viewOligosNotifierProvider
          ],
          $allTransitiveDependencies: const <ProviderOrFamily>{
            SessionNotifierProvider.$allTransitiveDependencies0,
            SessionNotifierProvider.$allTransitiveDependencies1,
            SessionNotifierProvider.$allTransitiveDependencies2,
            SessionNotifierProvider.$allTransitiveDependencies3,
            SessionNotifierProvider.$allTransitiveDependencies4,
          },
        );

  static const $allTransitiveDependencies0 = sequenceDatabaseNotifierProvider;
  static const $allTransitiveDependencies1 = layoutNotifierProvider;
  static const $allTransitiveDependencies2 =
      LayoutNotifierProvider.$allTransitiveDependencies0;
  static const $allTransitiveDependencies3 =
      LayoutNotifierProvider.$allTransitiveDependencies1;
  static const $allTransitiveDependencies4 =
      LayoutNotifierProvider.$allTransitiveDependencies2;

  @override
  String debugGetCreateSourceHash() => _$sessionNotifierHash();

  @$internal
  @override
  SessionNotifier create() => SessionNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Session value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Session>(value),
    );
  }
}

String _$sessionNotifierHash() => r'7ecac3dded21a15251989375c70d192dcccb1dd7';

abstract class _$SessionNotifier extends $Notifier<Session> {
  Session build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<Session, Session>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<Session, Session>, Session, Object?, Object?>;
    element.handleValue(ref, created);
  }
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
