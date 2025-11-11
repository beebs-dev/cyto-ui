import 'dart:async';
import 'dart:convert';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:oligotool/ensembl/cache_species.dart';
import 'package:oligotool/util.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ensembl.g.dart';

final baseUrl = 'https://rest.ensembl.org';

// Returns true if the ID is valid.
// ENS[species prefix][feature type prefix][a unique eleven digit number]
bool isValidId(String id) =>
    id.startsWith('ENS') &&
    id.length >= 14 &&
    id.substring(id.length - 11).codeUnits.every((c) => c >= 48 && c <= 57);

class SequenceNotFoundException implements Exception {
  final String id;
  final SequenceType type;

  SequenceNotFoundException(this.id, this.type);

  @override
  String toString() =>
      'SequenceNotFoundException: No sequence found for $type with id $id';
}

class SearchFilterSettings {
  final bool showGenes;
  final bool showTranscripts;
  final bool showProteins;
  final bool showOthers;

  const SearchFilterSettings({
    this.showGenes = true,
    this.showTranscripts = true,
    this.showProteins = true,
    this.showOthers = true,
  });

  bool get isHideAll =>
      !showGenes && !showTranscripts && !showProteins && !showOthers;

  factory SearchFilterSettings.fromJson(Map<String, dynamic> json) =>
      SearchFilterSettings(
        showGenes: json['g'] as bool? ?? true,
        showTranscripts: json['t'] as bool? ?? true,
        showProteins: json['p'] as bool? ?? true,
        showOthers: json['o'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'g': showGenes,
        't': showTranscripts,
        'p': showProteins,
        'o': showOthers,
      };

  SearchFilterSettings toggleShowGenes() => copyWith(showGenes: !showGenes);

  SearchFilterSettings toggleShowTranscripts() =>
      copyWith(showTranscripts: !showTranscripts);

  SearchFilterSettings toggleShowProteins() =>
      copyWith(showProteins: !showProteins);

  SearchFilterSettings toggleShowOthers() => copyWith(showOthers: !showOthers);

  SearchFilterSettings copyWith({
    bool? showGenes,
    bool? showTranscripts,
    bool? showProteins,
    bool? showOthers,
  }) =>
      SearchFilterSettings(
        showGenes: showGenes ?? this.showGenes,
        showTranscripts: showTranscripts ?? this.showTranscripts,
        showProteins: showProteins ?? this.showProteins,
        showOthers: showOthers ?? this.showOthers,
      );

  @override
  String toString() =>
      'SearchFilterSettings(showGenes: $showGenes, showTranscripts: $showTranscripts, showProteins: $showProteins, showOthers: $showOthers)';

  @override
  int get hashCode =>
      (showGenes.hashCode * 0x5DEECE06D.hashCode) ^
      (showTranscripts.hashCode * 0xBDADCE6FA.hashCode) ^
      (showProteins.hashCode * 0x2DAECE663.hashCode) ^
      (showOthers.hashCode * 0x9DEEC1669.hashCode);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    return other is SearchFilterSettings &&
        other.showGenes == showGenes &&
        other.showTranscripts == showTranscripts &&
        other.showProteins == showProteins &&
        other.showOthers == showOthers;
  }
}

class Entity {
  final String type;
  final String id;
  final int? version;

  Entity({required this.type, required this.id, this.version});

  factory Entity.fromJson(Map<String, dynamic> json) => Entity(
        type: json['type'] as String,
        id: json['id'] as String,
        version: (json['version'] as num?)?.toInt(),
      );

  @override
  String toString() => 'SearchResult(type: $type, id: $id, version: $version)';

  @override
  int get hashCode => type.hashCode ^ id.hashCode ^ version.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    return other is Entity &&
        other.type == type &&
        other.id == id &&
        other.version == version;
  }
}

abstract class EntityInfo {
  const EntityInfo();

  Entity get entity;

  factory EntityInfo.fromJson(Map<String, dynamic> json) {
    final type = json['object_type'] as String;
    switch (type) {
      case 'Gene':
        return GeneInfo.fromJson(json);
      case 'Transcript':
        return TranscriptInfo.fromJson(json);
      default:
        throw UnimplementedError('Unknown entity type: $type');
    }
  }
}

class GeneInfo extends EntityInfo {
  final String species;
  final String canonicalTranscript;
  final String source;
  final int start;
  final String assemblyName;
  final int strand;
  final String logicName;
  final String description;
  final String bioType;
  final String seqRegionName;
  final int version;
  final String id;
  final String displayName;
  final String objectType;
  final int end;
  final String dbType;
  final List<TranscriptInfo>? transcripts;

  const GeneInfo({
    required this.species,
    required this.canonicalTranscript,
    required this.source,
    required this.start,
    required this.assemblyName,
    required this.strand,
    required this.logicName,
    required this.description,
    required this.bioType,
    required this.seqRegionName,
    required this.version,
    required this.id,
    required this.displayName,
    required this.objectType,
    required this.end,
    required this.dbType,
    required this.transcripts,
  });

  @override
  Entity get entity => Entity(type: 'gene', id: id, version: version);

  factory GeneInfo.fromJson(Map<String, dynamic> json) => GeneInfo(
        species: json['species'] as String,
        canonicalTranscript: json['canonical_transcript'] as String,
        source: json['source'] as String,
        start: (json['start'] as num).toInt(),
        assemblyName: json['assembly_name'] as String,
        strand: (json['strand'] as num).toInt(),
        logicName: json['logic_name'] as String,
        description: json['description'] as String,
        bioType: json['biotype'] as String,
        seqRegionName: json['seq_region_name'] as String,
        version: (json['version'] as num).toInt(),
        id: json['id'] as String,
        displayName: json['display_name'] as String,
        objectType: json['object_type'] as String,
        end: (json['end'] as num).toInt(),
        dbType: json['db_type'] as String,
        transcripts: (json['Transcript'] as List?)
            ?.map((e) => e as Map<String, dynamic>)
            .map(TranscriptInfo.fromJson)
            .toList(),
      );

  @override
  String toString() =>
      'GeneInfo(species: $species, canonicalTranscript: $canonicalTranscript, source: $source, start: $start, assemblyName: $assemblyName, strand: $strand, logicName: $logicName, description: $description, bioType: $bioType, seqRegionName: $seqRegionName, version: $version, id: $id, displayName: $displayName, objectType: $objectType, end: $end, dbType: $dbType, transcripts: $transcripts)';

  @override
  int get hashCode =>
      species.hashCode ^
      canonicalTranscript.hashCode ^
      source.hashCode ^
      start.hashCode ^
      assemblyName.hashCode ^
      strand.hashCode ^
      logicName.hashCode ^
      description.hashCode ^
      bioType.hashCode ^
      seqRegionName.hashCode ^
      version.hashCode ^
      id.hashCode ^
      displayName.hashCode ^
      objectType.hashCode ^
      end.hashCode ^
      dbType.hashCode ^
      (transcripts?.length.hashCode ?? 0) ^
      (transcripts?.fold<int>(0, (p, c) => p ^ c.hashCode) ?? 0);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    return other is GeneInfo &&
            other.species == species &&
            other.canonicalTranscript == canonicalTranscript &&
            other.source == source &&
            other.start == start &&
            other.assemblyName == assemblyName &&
            other.strand == strand &&
            other.logicName == logicName &&
            other.description == description &&
            other.bioType == bioType &&
            other.seqRegionName == seqRegionName &&
            other.version == version &&
            other.id == id &&
            other.displayName == displayName &&
            other.objectType == objectType &&
            other.end == end &&
            other.dbType == dbType &&
            other.transcripts != null
        ? listEquals(other.transcripts!, transcripts!)
        : true;
  }
}

class TranscriptInfo extends EntityInfo {
  /// {
  ///   "species": "mus_musculus",
  ///   "start": 72887137,
  ///   "Parent": "ENSMUST00000249120",
  ///   "length": 102,
  ///   "end": 72887445,
  ///   "object_type": "Translation",
  ///   "db_type": "core",
  ///   "id": "ENSMUSP00000159587",
  ///   "version": 1
  /// }
  final String displayName;
  final String species;
  final int start;
  final String parent;
  final int length;
  final int end;
  final String objectType;
  final String dbType;
  final String id;
  final int version;

  const TranscriptInfo({
    required this.displayName,
    required this.species,
    required this.start,
    required this.parent,
    required this.length,
    required this.end,
    required this.objectType,
    required this.dbType,
    required this.id,
    required this.version,
  });

  @override
  Entity get entity => Entity(type: 'transcript', id: id, version: version);

  factory TranscriptInfo.fromJson(Map<String, dynamic> json) => TranscriptInfo(
        displayName: json['display_name']
            as String, //? ??//("${json['id'] as String}.${json['version'] as num}"),
        species: json['species'] as String,
        start: (json['start'] as num).toInt(),
        parent: json['Parent'] as String,
        length: (json['length'] as num).toInt(),
        end: (json['end'] as num).toInt(),
        objectType: json['object_type'] as String,
        dbType: json['db_type'] as String,
        id: json['id'] as String,
        version: (json['version'] as num).toInt(),
      );

  @override
  String toString() =>
      'TranscriptInfo(displayName: $displayName, species: $species, start: $start, parent: $parent, length: $length, end: $end, objectType: $objectType, dbType: $dbType, id: $id, version: $version)';

  @override
  int get hashCode =>
      displayName.hashCode ^
      species.hashCode ^
      start.hashCode ^
      parent.hashCode ^
      length.hashCode ^
      end.hashCode ^
      objectType.hashCode ^
      dbType.hashCode ^
      id.hashCode ^
      version.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    return other is TranscriptInfo &&
        other.displayName == displayName &&
        other.species == species &&
        other.start == start &&
        other.parent == parent &&
        other.length == length &&
        other.end == end &&
        other.objectType == objectType &&
        other.dbType == dbType &&
        other.id == id &&
        other.version == version;
  }
}

@riverpod
AsyncValue<List<Entity>> searchNoFilter(
  Ref ref, {
  required String species,
  required String query,
}) =>
    ref
        .watch(_getRequestProvider(
            uri:
                '/xrefs/symbol/$species/${Uri.encodeComponent(query)}?content-type=application/json'))
        .whenData((json) => (json as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .map(Entity.fromJson)
            .map((e) => e as Entity)
            .toList());

final _allTypes = ['gene', 'transcript', 'protein'];

@riverpod
AsyncValue<List<Entity>> search(
  Ref ref, {
  required String species,
  required String query,
  SearchFilterSettings? filters,
}) {
  final result =
      ref.watch(searchNoFilterProvider(species: species, query: query));
  if (filters == null) return result;
  return result.whenData((data) {
    final allowedTypes = <String>[
      if (filters.showGenes) 'gene',
      if (filters.showTranscripts) 'transcript',
      if (filters.showProteins) 'protein',
    ];
    return data.where((e) {
      final contains = allowedTypes.contains(e.type);
      if (contains) return true;
      if (filters.showOthers && !_allTypes.contains(e.type)) return true;
      return false;
    }).toList();
  });
}

// Maintain a set of IDs that were looked up with expand=true.
// This should only happen when contextually appropriate, e.g. when looking up genes.
// When those entities are looked up again, we can use expand=true to maximize cache hits.
final Set<String> _expanded = <String>{};

@riverpod
AsyncValue<dynamic> _lookupBase(
  Ref ref, {
  required String id,
  bool expand = false,
}) {
  // Always use expand=true for genes to maximize cache hits.
  if (expand) _expanded.add(id);
  var uri = '/lookup/id/$id?content-type=application/json';
  if (_expanded.contains(id)) uri += ';expand=1';
  return ref.watch(_getRequestProvider(uri: uri));
}

@riverpod
AsyncValue<EntityInfo> lookup(
  Ref ref, {
  required String id,
}) =>
    ref
        .watch(_lookupBaseProvider(id: id))
        .whenData((json) => EntityInfo.fromJson(json as Map<String, dynamic>));

@riverpod
AsyncValue<GeneInfo> lookupGene(
  Ref ref, {
  required String id,
}) =>
    ref
        .watch(_lookupBaseProvider(id: id, expand: true))
        .whenData((json) => GeneInfo.fromJson(json as Map<String, dynamic>));

@riverpod
AsyncValue<TranscriptInfo> lookupTranscript(
  Ref ref, {
  required String id,
}) =>
    ref.watch(_lookupBaseProvider(id: id)).whenData(
        (json) => TranscriptInfo.fromJson(json as Map<String, dynamic>));

enum SequenceType {
  genomic,
  cds,
  cdna,
  protein;

  @override
  String toString() {
    switch (this) {
      case SequenceType.genomic:
        return 'genomic';
      case SequenceType.cds:
        return 'CDS';
      case SequenceType.cdna:
        return 'cDNA';
      case SequenceType.protein:
        return 'protein';
    }
  }
}

@riverpod
Future<String> getSequence(
  Ref ref, {
  required String id,
  SequenceType type = SequenceType.cdna,
  int? start,
  int? end,
  int? expand3Prime,
  int? expand5Prime,
}) async {
  if (type != SequenceType.genomic &&
      (expand3Prime != null || expand5Prime != null)) {
    throw ArgumentError('documented ensembl api limitation:'
        ' expand3Prime and expand5Prime can only be used with genomic sequences');
  }
  var uri = '/sequence/id/$id?content-type=text/plain;type=${type.name}';
  if (start != null) uri += ';start=$start';
  if (end != null) uri += ';end=$end';
  if (expand3Prime != null) uri += ';expand_3prime=$expand3Prime';
  if (expand5Prime != null) uri += ';expand_5prime=$expand5Prime';
  return withCache(
      ref,
      await _doRequest(uri, onError: (resp) {
        if (resp.statusCode == 400) {
          throw SequenceNotFoundException(id, type);
        }
      }));
}

@riverpod
Future<List<SpeciesInfo>> listSpeciesNoCache(Ref ref,
        {bool hideStrainInfo = true}) =>
    withCache(
        ref,
        _doRequest(
                '/info/species?content-type=application/json;hide_strain_info=${hideStrainInfo ? 1 : 0}')
            .then((json) => ((jsonDecode(json)
                    as Map<String, dynamic>)['species'] as List<dynamic>)
                .map((e) => e as Map<String, dynamic>)
                .map(SpeciesInfo.fromJson)
                .toList()
              ..sort((a, b) => a.displayName.compareTo(b.displayName))));

@riverpod
List<SpeciesInfo> listSpecies(Ref ref, {bool hideStrainInfo = true}) =>
    ref.watch(listSpeciesNoCacheProvider(hideStrainInfo: hideStrainInfo)).when(
          data: (species) => species,
          loading: () => cachedSpecies,
          error: (error, stack) {
            print('Error loading species: $error');
            print('Defaulting to cached species');
            return cachedSpecies;
          },
        );

@riverpod
String speciesDisplayName(Ref ref, {required String name}) =>
    ref.watch(listSpeciesProvider(hideStrainInfo: true).select((species) =>
        species.firstWhereOrNull((s) => s.name == name)?.displayName)) ??
    name;

/// Keeps the [value] alive in the [ref] for some time after the last access.
T withCache<T>(Ref ref, T value) {
  final link = ref.keepAlive();
  Timer? timer;
  ref
    ..onDispose(() => timer?.cancel())
    ..onCancel(() => timer = Timer(const Duration(seconds: 60), link.close))
    ..onResume(() => timer?.cancel());
  return value;
}

Future<String> _doRequest(
  String uri, {
  void Function(http.Response)? onError,
}) async {
  final resp = await http.get(Uri.parse('$baseUrl$uri'));
  if (resp.statusCode != 200) {
    if (onError != null) onError(resp);
    throw Exception('Request $uri failed with status code ${resp.statusCode}');
  }
  return resp.body;
}

/// A provider at the GET request level.
/// This is used to cache the results of GET requests.
@riverpod
AsyncValue<dynamic> _getRequest(
  Ref ref, {
  required String uri,
  void Function(http.Response)? onError,
}) =>
    ref
        .watch(_getRequestStringProvider(uri: uri, onError: onError))
        .whenData((data) => jsonDecode(data));

/// A provider at the GET request level.
/// This is used to cache the results of GET requests.
@riverpod
Future<String> _getRequestString(
  Ref ref, {
  required String uri,
  void Function(http.Response)? onError,
}) async =>
    withCache(ref, await _doRequest(uri, onError: onError));
