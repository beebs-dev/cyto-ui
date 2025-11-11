// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ensembl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(searchNoFilter)
const searchNoFilterProvider = SearchNoFilterFamily._();

final class SearchNoFilterProvider extends $FunctionalProvider<
    AsyncValue<List<Entity>>,
    AsyncValue<List<Entity>>,
    AsyncValue<List<Entity>>> with $Provider<AsyncValue<List<Entity>>> {
  const SearchNoFilterProvider._(
      {required SearchNoFilterFamily super.from,
      required ({
        String species,
        String query,
      })
          super.argument})
      : super(
          retry: null,
          name: r'searchNoFilterProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$searchNoFilterHash();

  @override
  String toString() {
    return r'searchNoFilterProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Entity>>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<List<Entity>> create(Ref ref) {
    final argument = this.argument as ({
      String species,
      String query,
    });
    return searchNoFilter(
      ref,
      species: argument.species,
      query: argument.query,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Entity>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Entity>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SearchNoFilterProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$searchNoFilterHash() => r'6d16087bd0e9147637a8a7db194c0cd3ad5c9f61';

final class SearchNoFilterFamily extends $Family
    with
        $FunctionalFamilyOverride<
            AsyncValue<List<Entity>>,
            ({
              String species,
              String query,
            })> {
  const SearchNoFilterFamily._()
      : super(
          retry: null,
          name: r'searchNoFilterProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  SearchNoFilterProvider call({
    required String species,
    required String query,
  }) =>
      SearchNoFilterProvider._(argument: (
        species: species,
        query: query,
      ), from: this);

  @override
  String toString() => r'searchNoFilterProvider';
}

@ProviderFor(search)
const searchProvider = SearchFamily._();

final class SearchProvider extends $FunctionalProvider<
    AsyncValue<List<Entity>>,
    AsyncValue<List<Entity>>,
    AsyncValue<List<Entity>>> with $Provider<AsyncValue<List<Entity>>> {
  const SearchProvider._(
      {required SearchFamily super.from,
      required ({
        String species,
        String query,
        SearchFilterSettings? filters,
      })
          super.argument})
      : super(
          retry: null,
          name: r'searchProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$searchHash();

  @override
  String toString() {
    return r'searchProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Entity>>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<List<Entity>> create(Ref ref) {
    final argument = this.argument as ({
      String species,
      String query,
      SearchFilterSettings? filters,
    });
    return search(
      ref,
      species: argument.species,
      query: argument.query,
      filters: argument.filters,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Entity>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Entity>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SearchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$searchHash() => r'4f1d5857f810c09416ae7f19d2cf0939b5804a7c';

final class SearchFamily extends $Family
    with
        $FunctionalFamilyOverride<
            AsyncValue<List<Entity>>,
            ({
              String species,
              String query,
              SearchFilterSettings? filters,
            })> {
  const SearchFamily._()
      : super(
          retry: null,
          name: r'searchProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  SearchProvider call({
    required String species,
    required String query,
    SearchFilterSettings? filters,
  }) =>
      SearchProvider._(argument: (
        species: species,
        query: query,
        filters: filters,
      ), from: this);

  @override
  String toString() => r'searchProvider';
}

@ProviderFor(_lookupBase)
const _lookupBaseProvider = _LookupBaseFamily._();

final class _LookupBaseProvider extends $FunctionalProvider<
    AsyncValue<dynamic>,
    AsyncValue<dynamic>,
    AsyncValue<dynamic>> with $Provider<AsyncValue<dynamic>> {
  const _LookupBaseProvider._(
      {required _LookupBaseFamily super.from,
      required ({
        String id,
        bool expand,
      })
          super.argument})
      : super(
          retry: null,
          name: r'_lookupBaseProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$lookupBaseHash();

  @override
  String toString() {
    return r'_lookupBaseProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<dynamic>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<dynamic> create(Ref ref) {
    final argument = this.argument as ({
      String id,
      bool expand,
    });
    return _lookupBase(
      ref,
      id: argument.id,
      expand: argument.expand,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<dynamic>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is _LookupBaseProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lookupBaseHash() => r'52593c291b98f46f98e9aefce302487f07943b23';

final class _LookupBaseFamily extends $Family
    with
        $FunctionalFamilyOverride<
            AsyncValue<dynamic>,
            ({
              String id,
              bool expand,
            })> {
  const _LookupBaseFamily._()
      : super(
          retry: null,
          name: r'_lookupBaseProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  _LookupBaseProvider call({
    required String id,
    bool expand = false,
  }) =>
      _LookupBaseProvider._(argument: (
        id: id,
        expand: expand,
      ), from: this);

  @override
  String toString() => r'_lookupBaseProvider';
}

@ProviderFor(lookup)
const lookupProvider = LookupFamily._();

final class LookupProvider extends $FunctionalProvider<
    AsyncValue<EntityInfo>,
    AsyncValue<EntityInfo>,
    AsyncValue<EntityInfo>> with $Provider<AsyncValue<EntityInfo>> {
  const LookupProvider._(
      {required LookupFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'lookupProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$lookupHash();

  @override
  String toString() {
    return r'lookupProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<EntityInfo>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<EntityInfo> create(Ref ref) {
    final argument = this.argument as String;
    return lookup(
      ref,
      id: argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<EntityInfo> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<EntityInfo>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LookupProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lookupHash() => r'484ef90136574c5b404211da2d0aed804051267b';

final class LookupFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<EntityInfo>, String> {
  const LookupFamily._()
      : super(
          retry: null,
          name: r'lookupProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  LookupProvider call({
    required String id,
  }) =>
      LookupProvider._(argument: id, from: this);

  @override
  String toString() => r'lookupProvider';
}

@ProviderFor(lookupGene)
const lookupGeneProvider = LookupGeneFamily._();

final class LookupGeneProvider extends $FunctionalProvider<
    AsyncValue<GeneInfo>,
    AsyncValue<GeneInfo>,
    AsyncValue<GeneInfo>> with $Provider<AsyncValue<GeneInfo>> {
  const LookupGeneProvider._(
      {required LookupGeneFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'lookupGeneProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$lookupGeneHash();

  @override
  String toString() {
    return r'lookupGeneProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<GeneInfo>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<GeneInfo> create(Ref ref) {
    final argument = this.argument as String;
    return lookupGene(
      ref,
      id: argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<GeneInfo> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<GeneInfo>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LookupGeneProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lookupGeneHash() => r'c97fed590eb314bb6ad846af392112cdf96ce17b';

final class LookupGeneFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<GeneInfo>, String> {
  const LookupGeneFamily._()
      : super(
          retry: null,
          name: r'lookupGeneProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  LookupGeneProvider call({
    required String id,
  }) =>
      LookupGeneProvider._(argument: id, from: this);

  @override
  String toString() => r'lookupGeneProvider';
}

@ProviderFor(lookupTranscript)
const lookupTranscriptProvider = LookupTranscriptFamily._();

final class LookupTranscriptProvider extends $FunctionalProvider<
    AsyncValue<TranscriptInfo>,
    AsyncValue<TranscriptInfo>,
    AsyncValue<TranscriptInfo>> with $Provider<AsyncValue<TranscriptInfo>> {
  const LookupTranscriptProvider._(
      {required LookupTranscriptFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'lookupTranscriptProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$lookupTranscriptHash();

  @override
  String toString() {
    return r'lookupTranscriptProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<TranscriptInfo>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<TranscriptInfo> create(Ref ref) {
    final argument = this.argument as String;
    return lookupTranscript(
      ref,
      id: argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<TranscriptInfo> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<TranscriptInfo>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LookupTranscriptProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lookupTranscriptHash() => r'bc47a46f9abeefdd7417183ad23f8a5db94ec89f';

final class LookupTranscriptFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<TranscriptInfo>, String> {
  const LookupTranscriptFamily._()
      : super(
          retry: null,
          name: r'lookupTranscriptProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  LookupTranscriptProvider call({
    required String id,
  }) =>
      LookupTranscriptProvider._(argument: id, from: this);

  @override
  String toString() => r'lookupTranscriptProvider';
}

@ProviderFor(getSequence)
const getSequenceProvider = GetSequenceFamily._();

final class GetSequenceProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  const GetSequenceProvider._(
      {required GetSequenceFamily super.from,
      required ({
        String id,
        SequenceType type,
        int? start,
        int? end,
        int? expand3Prime,
        int? expand5Prime,
      })
          super.argument})
      : super(
          retry: null,
          name: r'getSequenceProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$getSequenceHash();

  @override
  String toString() {
    return r'getSequenceProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    final argument = this.argument as ({
      String id,
      SequenceType type,
      int? start,
      int? end,
      int? expand3Prime,
      int? expand5Prime,
    });
    return getSequence(
      ref,
      id: argument.id,
      type: argument.type,
      start: argument.start,
      end: argument.end,
      expand3Prime: argument.expand3Prime,
      expand5Prime: argument.expand5Prime,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GetSequenceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$getSequenceHash() => r'd93302f16e9e1b14fb1ec166320ea4f30909c1b2';

final class GetSequenceFamily extends $Family
    with
        $FunctionalFamilyOverride<
            FutureOr<String>,
            ({
              String id,
              SequenceType type,
              int? start,
              int? end,
              int? expand3Prime,
              int? expand5Prime,
            })> {
  const GetSequenceFamily._()
      : super(
          retry: null,
          name: r'getSequenceProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  GetSequenceProvider call({
    required String id,
    SequenceType type = SequenceType.cdna,
    int? start,
    int? end,
    int? expand3Prime,
    int? expand5Prime,
  }) =>
      GetSequenceProvider._(argument: (
        id: id,
        type: type,
        start: start,
        end: end,
        expand3Prime: expand3Prime,
        expand5Prime: expand5Prime,
      ), from: this);

  @override
  String toString() => r'getSequenceProvider';
}

@ProviderFor(listSpeciesNoCache)
const listSpeciesNoCacheProvider = ListSpeciesNoCacheFamily._();

final class ListSpeciesNoCacheProvider extends $FunctionalProvider<
        AsyncValue<List<SpeciesInfo>>,
        List<SpeciesInfo>,
        FutureOr<List<SpeciesInfo>>>
    with
        $FutureModifier<List<SpeciesInfo>>,
        $FutureProvider<List<SpeciesInfo>> {
  const ListSpeciesNoCacheProvider._(
      {required ListSpeciesNoCacheFamily super.from,
      required bool super.argument})
      : super(
          retry: null,
          name: r'listSpeciesNoCacheProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$listSpeciesNoCacheHash();

  @override
  String toString() {
    return r'listSpeciesNoCacheProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<SpeciesInfo>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<SpeciesInfo>> create(Ref ref) {
    final argument = this.argument as bool;
    return listSpeciesNoCache(
      ref,
      hideStrainInfo: argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ListSpeciesNoCacheProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$listSpeciesNoCacheHash() =>
    r'865fa8993a32344d1ce69c1179538eb0f14203a0';

final class ListSpeciesNoCacheFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<SpeciesInfo>>, bool> {
  const ListSpeciesNoCacheFamily._()
      : super(
          retry: null,
          name: r'listSpeciesNoCacheProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  ListSpeciesNoCacheProvider call({
    bool hideStrainInfo = true,
  }) =>
      ListSpeciesNoCacheProvider._(argument: hideStrainInfo, from: this);

  @override
  String toString() => r'listSpeciesNoCacheProvider';
}

@ProviderFor(listSpecies)
const listSpeciesProvider = ListSpeciesFamily._();

final class ListSpeciesProvider extends $FunctionalProvider<List<SpeciesInfo>,
    List<SpeciesInfo>, List<SpeciesInfo>> with $Provider<List<SpeciesInfo>> {
  const ListSpeciesProvider._(
      {required ListSpeciesFamily super.from, required bool super.argument})
      : super(
          retry: null,
          name: r'listSpeciesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$listSpeciesHash();

  @override
  String toString() {
    return r'listSpeciesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<SpeciesInfo>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<SpeciesInfo> create(Ref ref) {
    final argument = this.argument as bool;
    return listSpecies(
      ref,
      hideStrainInfo: argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SpeciesInfo> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SpeciesInfo>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ListSpeciesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$listSpeciesHash() => r'c7c9e9bee5ae4917ae1b4017a819047a8bdc5a5c';

final class ListSpeciesFamily extends $Family
    with $FunctionalFamilyOverride<List<SpeciesInfo>, bool> {
  const ListSpeciesFamily._()
      : super(
          retry: null,
          name: r'listSpeciesProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  ListSpeciesProvider call({
    bool hideStrainInfo = true,
  }) =>
      ListSpeciesProvider._(argument: hideStrainInfo, from: this);

  @override
  String toString() => r'listSpeciesProvider';
}

@ProviderFor(speciesDisplayName)
const speciesDisplayNameProvider = SpeciesDisplayNameFamily._();

final class SpeciesDisplayNameProvider
    extends $FunctionalProvider<String, String, String> with $Provider<String> {
  const SpeciesDisplayNameProvider._(
      {required SpeciesDisplayNameFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'speciesDisplayNameProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$speciesDisplayNameHash();

  @override
  String toString() {
    return r'speciesDisplayNameProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    final argument = this.argument as String;
    return speciesDisplayName(
      ref,
      name: argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SpeciesDisplayNameProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$speciesDisplayNameHash() =>
    r'859f14add575246401c53271f4093c70ecea963a';

final class SpeciesDisplayNameFamily extends $Family
    with $FunctionalFamilyOverride<String, String> {
  const SpeciesDisplayNameFamily._()
      : super(
          retry: null,
          name: r'speciesDisplayNameProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  SpeciesDisplayNameProvider call({
    required String name,
  }) =>
      SpeciesDisplayNameProvider._(argument: name, from: this);

  @override
  String toString() => r'speciesDisplayNameProvider';
}

/// A provider at the GET request level.
/// This is used to cache the results of GET requests.
@ProviderFor(_getRequest)
const _getRequestProvider = _GetRequestFamily._();

/// A provider at the GET request level.
/// This is used to cache the results of GET requests.
final class _GetRequestProvider extends $FunctionalProvider<
    AsyncValue<dynamic>,
    AsyncValue<dynamic>,
    AsyncValue<dynamic>> with $Provider<AsyncValue<dynamic>> {
  /// A provider at the GET request level.
  /// This is used to cache the results of GET requests.
  const _GetRequestProvider._(
      {required _GetRequestFamily super.from,
      required ({
        String uri,
        void Function(http.Response)? onError,
      })
          super.argument})
      : super(
          retry: null,
          name: r'_getRequestProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$getRequestHash();

  @override
  String toString() {
    return r'_getRequestProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<dynamic>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<dynamic> create(Ref ref) {
    final argument = this.argument as ({
      String uri,
      void Function(http.Response)? onError,
    });
    return _getRequest(
      ref,
      uri: argument.uri,
      onError: argument.onError,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<dynamic>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is _GetRequestProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$getRequestHash() => r'ca064f557b1f795b4f995876555ab2889056f882';

/// A provider at the GET request level.
/// This is used to cache the results of GET requests.
final class _GetRequestFamily extends $Family
    with
        $FunctionalFamilyOverride<
            AsyncValue<dynamic>,
            ({
              String uri,
              void Function(http.Response)? onError,
            })> {
  const _GetRequestFamily._()
      : super(
          retry: null,
          name: r'_getRequestProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// A provider at the GET request level.
  /// This is used to cache the results of GET requests.
  _GetRequestProvider call({
    required String uri,
    void Function(http.Response)? onError,
  }) =>
      _GetRequestProvider._(argument: (
        uri: uri,
        onError: onError,
      ), from: this);

  @override
  String toString() => r'_getRequestProvider';
}

/// A provider at the GET request level.
/// This is used to cache the results of GET requests.
@ProviderFor(_getRequestString)
const _getRequestStringProvider = _GetRequestStringFamily._();

/// A provider at the GET request level.
/// This is used to cache the results of GET requests.
final class _GetRequestStringProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// A provider at the GET request level.
  /// This is used to cache the results of GET requests.
  const _GetRequestStringProvider._(
      {required _GetRequestStringFamily super.from,
      required ({
        String uri,
        void Function(http.Response)? onError,
      })
          super.argument})
      : super(
          retry: null,
          name: r'_getRequestStringProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$getRequestStringHash();

  @override
  String toString() {
    return r'_getRequestStringProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    final argument = this.argument as ({
      String uri,
      void Function(http.Response)? onError,
    });
    return _getRequestString(
      ref,
      uri: argument.uri,
      onError: argument.onError,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is _GetRequestStringProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$getRequestStringHash() => r'7c27e56d3a1c765c3faa6ab254bedb55174b6aca';

/// A provider at the GET request level.
/// This is used to cache the results of GET requests.
final class _GetRequestStringFamily extends $Family
    with
        $FunctionalFamilyOverride<
            FutureOr<String>,
            ({
              String uri,
              void Function(http.Response)? onError,
            })> {
  const _GetRequestStringFamily._()
      : super(
          retry: null,
          name: r'_getRequestStringProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// A provider at the GET request level.
  /// This is used to cache the results of GET requests.
  _GetRequestStringProvider call({
    required String uri,
    void Function(http.Response)? onError,
  }) =>
      _GetRequestStringProvider._(argument: (
        uri: uri,
        onError: onError,
      ), from: this);

  @override
  String toString() => r'_getRequestStringProvider';
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
