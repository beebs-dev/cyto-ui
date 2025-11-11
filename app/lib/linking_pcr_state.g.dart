// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'linking_pcr_state.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(EditorStateNotifier)
const editorStateNotifierProvider = EditorStateNotifierProvider._();

final class EditorStateNotifierProvider
    extends $NotifierProvider<EditorStateNotifier, EditorState> {
  const EditorStateNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'editorStateNotifierProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$editorStateNotifierHash();

  @$internal
  @override
  EditorStateNotifier create() => EditorStateNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EditorState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EditorState>(value),
    );
  }
}

String _$editorStateNotifierHash() =>
    r'0c39155d6e50fa5d2b003884cac9b07ce49f7261';

abstract class _$EditorStateNotifier extends $Notifier<EditorState> {
  EditorState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<EditorState, EditorState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<EditorState, EditorState>, EditorState, Object?, Object?>;
    element.handleValue(ref, created);
  }
}

@ProviderFor(ThermoAnalysisNotifier)
const thermoAnalysisNotifierProvider = ThermoAnalysisNotifierProvider._();

final class ThermoAnalysisNotifierProvider
    extends $NotifierProvider<ThermoAnalysisNotifier, ThermoAnalysis> {
  const ThermoAnalysisNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'thermoAnalysisNotifierProvider',
          isAutoDispose: false,
          dependencies: const <ProviderOrFamily>[
            editorStateNotifierProvider,
            sequenceDatabaseNotifierProvider,
            viewOligosNotifierProvider
          ],
          $allTransitiveDependencies: const <ProviderOrFamily>{
            ThermoAnalysisNotifierProvider.$allTransitiveDependencies0,
            ThermoAnalysisNotifierProvider.$allTransitiveDependencies1,
            ThermoAnalysisNotifierProvider.$allTransitiveDependencies2,
            ThermoAnalysisNotifierProvider.$allTransitiveDependencies3,
          },
        );

  static const $allTransitiveDependencies0 = editorStateNotifierProvider;
  static const $allTransitiveDependencies1 = sequenceDatabaseNotifierProvider;
  static const $allTransitiveDependencies2 = viewOligosNotifierProvider;
  static const $allTransitiveDependencies3 =
      ViewOligosNotifierProvider.$allTransitiveDependencies1;

  @override
  String debugGetCreateSourceHash() => _$thermoAnalysisNotifierHash();

  @$internal
  @override
  ThermoAnalysisNotifier create() => ThermoAnalysisNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThermoAnalysis value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThermoAnalysis>(value),
    );
  }
}

String _$thermoAnalysisNotifierHash() =>
    r'1159e7ac7d8276d45abaf329a56f935d2c13997f';

abstract class _$ThermoAnalysisNotifier extends $Notifier<ThermoAnalysis> {
  ThermoAnalysis build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<ThermoAnalysis, ThermoAnalysis>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<ThermoAnalysis, ThermoAnalysis>,
        ThermoAnalysis,
        Object?,
        Object?>;
    element.handleValue(ref, created);
  }
}

@ProviderFor(PendingOligoStateNotifier)
const pendingOligoStateNotifierProvider = PendingOligoStateNotifierProvider._();

final class PendingOligoStateNotifierProvider
    extends $NotifierProvider<PendingOligoStateNotifier, PendingOligoState> {
  const PendingOligoStateNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'pendingOligoStateNotifierProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$pendingOligoStateNotifierHash();

  @$internal
  @override
  PendingOligoStateNotifier create() => PendingOligoStateNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PendingOligoState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PendingOligoState>(value),
    );
  }
}

String _$pendingOligoStateNotifierHash() =>
    r'bf474774b9d63a1c9adb3d1ebc7cf91615500921';

abstract class _$PendingOligoStateNotifier
    extends $Notifier<PendingOligoState> {
  PendingOligoState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<PendingOligoState, PendingOligoState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<PendingOligoState, PendingOligoState>,
        PendingOligoState,
        Object?,
        Object?>;
    element.handleValue(ref, created);
  }
}

@ProviderFor(ViewOligosNotifier)
const viewOligosNotifierProvider = ViewOligosNotifierProvider._();

final class ViewOligosNotifierProvider
    extends $NotifierProvider<ViewOligosNotifier, List<LinkingOligo>> {
  const ViewOligosNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'viewOligosNotifierProvider',
          isAutoDispose: false,
          dependencies: const <ProviderOrFamily>[
            editorStateNotifierProvider,
            pendingOligoStateNotifierProvider,
            sequenceDatabaseNotifierProvider
          ],
          $allTransitiveDependencies: const <ProviderOrFamily>[
            ViewOligosNotifierProvider.$allTransitiveDependencies0,
            ViewOligosNotifierProvider.$allTransitiveDependencies1,
            ViewOligosNotifierProvider.$allTransitiveDependencies2,
          ],
        );

  static const $allTransitiveDependencies0 = editorStateNotifierProvider;
  static const $allTransitiveDependencies1 = pendingOligoStateNotifierProvider;
  static const $allTransitiveDependencies2 = sequenceDatabaseNotifierProvider;

  @override
  String debugGetCreateSourceHash() => _$viewOligosNotifierHash();

  @$internal
  @override
  ViewOligosNotifier create() => ViewOligosNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LinkingOligo> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LinkingOligo>>(value),
    );
  }
}

String _$viewOligosNotifierHash() =>
    r'0ae665d67997428f4767177cd1231f17f14e7225';

abstract class _$ViewOligosNotifier extends $Notifier<List<LinkingOligo>> {
  List<LinkingOligo> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<List<LinkingOligo>, List<LinkingOligo>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<List<LinkingOligo>, List<LinkingOligo>>,
        List<LinkingOligo>,
        Object?,
        Object?>;
    element.handleValue(ref, created);
  }
}

@ProviderFor(calcThermo)
const calcThermoProvider = CalcThermoFamily._();

final class CalcThermoProvider
    extends $FunctionalProvider<ThermoResult, ThermoResult, ThermoResult>
    with $Provider<ThermoResult> {
  const CalcThermoProvider._(
      {required CalcThermoFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'calcThermoProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$calcThermoHash();

  @override
  String toString() {
    return r'calcThermoProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<ThermoResult> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThermoResult create(Ref ref) {
    final argument = this.argument as String;
    return calcThermo(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThermoResult value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThermoResult>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CalcThermoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$calcThermoHash() => r'5099e4546a81b8d64560ce21d948fff3a01229b2';

final class CalcThermoFamily extends $Family
    with $FunctionalFamilyOverride<ThermoResult, String> {
  const CalcThermoFamily._()
      : super(
          retry: null,
          name: r'calcThermoProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  CalcThermoProvider call(
    String seq,
  ) =>
      CalcThermoProvider._(argument: seq, from: this);

  @override
  String toString() => r'calcThermoProvider';
}

@ProviderFor(LiveThermoAnalysisNotifier)
const liveThermoAnalysisNotifierProvider =
    LiveThermoAnalysisNotifierProvider._();

final class LiveThermoAnalysisNotifierProvider
    extends $NotifierProvider<LiveThermoAnalysisNotifier, ThermoAnalysis> {
  const LiveThermoAnalysisNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'liveThermoAnalysisNotifierProvider',
          isAutoDispose: false,
          dependencies: const <ProviderOrFamily>[
            editorStateNotifierProvider,
            sequenceDatabaseNotifierProvider,
            thermoAnalysisNotifierProvider,
            pendingOligoStateNotifierProvider,
            viewOligosNotifierProvider
          ],
          $allTransitiveDependencies: const <ProviderOrFamily>{
            LiveThermoAnalysisNotifierProvider.$allTransitiveDependencies0,
            LiveThermoAnalysisNotifierProvider.$allTransitiveDependencies1,
            LiveThermoAnalysisNotifierProvider.$allTransitiveDependencies2,
            LiveThermoAnalysisNotifierProvider.$allTransitiveDependencies3,
            LiveThermoAnalysisNotifierProvider.$allTransitiveDependencies4,
          },
        );

  static const $allTransitiveDependencies0 = editorStateNotifierProvider;
  static const $allTransitiveDependencies1 = sequenceDatabaseNotifierProvider;
  static const $allTransitiveDependencies2 = thermoAnalysisNotifierProvider;
  static const $allTransitiveDependencies3 =
      ThermoAnalysisNotifierProvider.$allTransitiveDependencies2;
  static const $allTransitiveDependencies4 =
      ThermoAnalysisNotifierProvider.$allTransitiveDependencies3;

  @override
  String debugGetCreateSourceHash() => _$liveThermoAnalysisNotifierHash();

  @$internal
  @override
  LiveThermoAnalysisNotifier create() => LiveThermoAnalysisNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThermoAnalysis value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThermoAnalysis>(value),
    );
  }
}

String _$liveThermoAnalysisNotifierHash() =>
    r'f9deef50ad4ce9116d6722c6369b642f2841304f';

abstract class _$LiveThermoAnalysisNotifier extends $Notifier<ThermoAnalysis> {
  ThermoAnalysis build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<ThermoAnalysis, ThermoAnalysis>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<ThermoAnalysis, ThermoAnalysis>,
        ThermoAnalysis,
        Object?,
        Object?>;
    element.handleValue(ref, created);
  }
}

@ProviderFor(LayoutNotifier)
const layoutNotifierProvider = LayoutNotifierFamily._();

final class LayoutNotifierProvider
    extends $NotifierProvider<LayoutNotifier, List<OligoLayout>> {
  const LayoutNotifierProvider._(
      {required LayoutNotifierFamily super.from, required bool super.argument})
      : super(
          retry: null,
          name: r'layoutNotifierProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  static const $allTransitiveDependencies0 = viewOligosNotifierProvider;
  static const $allTransitiveDependencies1 =
      ViewOligosNotifierProvider.$allTransitiveDependencies0;
  static const $allTransitiveDependencies2 =
      ViewOligosNotifierProvider.$allTransitiveDependencies1;
  static const $allTransitiveDependencies3 =
      ViewOligosNotifierProvider.$allTransitiveDependencies2;

  @override
  String debugGetCreateSourceHash() => _$layoutNotifierHash();

  @override
  String toString() {
    return r'layoutNotifierProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LayoutNotifier create() => LayoutNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<OligoLayout> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<OligoLayout>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LayoutNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$layoutNotifierHash() => r'5a1a583095521e01713caf83dec91113e9aba627';

final class LayoutNotifierFamily extends $Family
    with
        $ClassFamilyOverride<LayoutNotifier, List<OligoLayout>,
            List<OligoLayout>, List<OligoLayout>, bool> {
  const LayoutNotifierFamily._()
      : super(
          retry: null,
          name: r'layoutNotifierProvider',
          dependencies: const <ProviderOrFamily>[
            viewOligosNotifierProvider,
            sequenceDatabaseNotifierProvider
          ],
          $allTransitiveDependencies: const <ProviderOrFamily>{
            LayoutNotifierProvider.$allTransitiveDependencies0,
            LayoutNotifierProvider.$allTransitiveDependencies1,
            LayoutNotifierProvider.$allTransitiveDependencies2,
            LayoutNotifierProvider.$allTransitiveDependencies3,
          },
          isAutoDispose: false,
        );

  LayoutNotifierProvider call({
    required bool forward,
  }) =>
      LayoutNotifierProvider._(argument: forward, from: this);

  @override
  String toString() => r'layoutNotifierProvider';
}

abstract class _$LayoutNotifier extends $Notifier<List<OligoLayout>> {
  late final _$args = ref.$arg as bool;
  bool get forward => _$args;

  List<OligoLayout> build({
    required bool forward,
  });
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build(
      forward: _$args,
    );
    final ref = this.ref as $Ref<List<OligoLayout>, List<OligoLayout>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<List<OligoLayout>, List<OligoLayout>>,
        List<OligoLayout>,
        Object?,
        Object?>;
    element.handleValue(ref, created);
  }
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
