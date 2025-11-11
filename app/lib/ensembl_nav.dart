import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/autosave.dart';
import 'package:oligotool/util.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:oligotool/ensembl/ensembl.dart' as ensembl;

part 'ensembl_nav.g.dart';

abstract class NavHistory {
  const NavHistory();

  @override
  String toString();

  @override
  int get hashCode;

  @override
  bool operator ==(Object other);
}

class Search extends NavHistory {
  final ensembl.SearchFilterSettings filters;
  final String species;
  final String query;

  const Search({
    required this.filters,
    required this.species,
    required this.query,
  });

  static const initial = Search(
    filters: ensembl.SearchFilterSettings(),
    species: 'mus_musculus',
    query: '',
  );

  Search copyWith({
    ensembl.SearchFilterSettings? filters,
    String? species,
    String? query,
  }) =>
      Search(
        filters: filters ?? this.filters,
        species: species ?? this.species,
        query: query ?? this.query,
      );

  @override
  String toString() =>
      'SearchNavHistory(query: $query, species: $species, filters: $filters)';

  @override
  int get hashCode => filters.hashCode ^ species.hashCode ^ query.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    final Search otherHistory = other as Search;
    return filters == otherHistory.filters &&
        species == otherHistory.species &&
        query == otherHistory.query;
  }
}

class EntityDetails extends NavHistory {
  final String id;

  const EntityDetails(this.id);

  @override
  String toString() => 'EntityDetailsHistory($id)';

  @override
  int get hashCode => id.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    final EntityDetails otherHistory = other as EntityDetails;
    return id == otherHistory.id;
  }
}

const maxHistoryLength = 100;

class EnsemblNav {
  final List<NavHistory> back;
  final List<NavHistory> next;
  final NavHistory current;
  final Search search;

  const EnsemblNav({
    required this.back,
    required this.next,
    required this.current,
    required this.search,
  });

  static const initial = EnsemblNav(
    back: [],
    next: [],
    current: Search.initial,
    search: Search.initial,
  );

  EnsemblNav goTo(NavHistory target, {bool undoable = true}) =>
      target == current
          ? this
          : undoable
              ? EnsemblNav(
                  back: [
                    ...(back.length > maxHistoryLength
                        ? back.sublist(back.length - maxHistoryLength)
                        : back),
                    current,
                  ],
                  current: target,
                  search: search,
                  next: [],
                )
              : copyWith(current: target);

  EnsemblNav goBack() {
    if (back.isEmpty) return this;
    return copyWith(
      back: back.sublist(0, back.length - 1),
      next: [...next, current],
      current: back.last,
    );
  }

  EnsemblNav goNext() {
    if (next.isEmpty) return this;
    return copyWith(
      back: [...back, current],
      next: next.sublist(0, next.length - 1),
      current: next.last,
    );
  }

  EnsemblNav close() => copyWith(
        back: [],
        next: [],
        current: back.isNotEmpty ? back.first : Search.initial,
      );

  EnsemblNav copyWith({
    List<NavHistory>? back,
    List<NavHistory>? next,
    NavHistory? current,
    Search? search,
  }) =>
      EnsemblNav(
        back: back ?? this.back,
        next: next ?? this.next,
        current: current ?? this.current,
        search: search ?? this.search,
      );

  @override
  int get hashCode =>
      back.fold(back.length.hashCode, (p, c) => p ^ c.hashCode) ^
      next.fold(next.length.hashCode, (p, c) => p ^ c.hashCode) ^
      current.hashCode ^
      search.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    final EnsemblNav otherNav = other as EnsemblNav;
    return current == otherNav.current &&
        listEquals(back, otherNav.back) &&
        listEquals(next, otherNav.next) &&
        search == otherNav.search;
  }
}

@riverpod
AsyncValue<List<ensembl.Entity>> searchWithSettings(Ref ref) {
  final search =
      ref.watch(ensemblNavNotifierProvider.select((nav) => nav.search));
  return ref.watch(ensembl.searchProvider(
    query: search.query,
    species: search.species,
    filters: search.filters,
  ));
}

@Riverpod(keepAlive: true)
class EnsemblNavNotifier extends _$EnsemblNavNotifier with Autosave {
  final EnsemblNav? initialValue;

  EnsemblNavNotifier({this.initialValue});

  bool _assign(EnsemblNav newState) {
    if (state == newState) return false;
    state = newState;
    return true;
  }

  void goBack() => _assign(state.goBack());

  void goNext() => _assign(state.goNext());

  void close() => _assign(state.close());

  void goTo(NavHistory history, {bool undoable = true}) =>
      _assign(state.goTo(history, undoable: undoable));

  void goToSearch() {
    if (state.current is Search) return;
    _assign(state.goTo(state.search, undoable: true));
  }

  void searchWith({
    String? query,
    ensembl.SearchFilterSettings? filters,
    String? species,
  }) {
    if (query != null && ensembl.isValidId(query)) {
      final current = state.current;
      if (current is EntityDetails && current.id == query) {
        // Don't actually do the search yet, we're already on the page.
        _assign(state.copyWith(search: state.search.copyWith(query: query)));
        return;
      } else {
        // Go directly to the page.
        _assign(state.goTo(EntityDetails(query)));
        return;
      }
    }
    final search = state.search.copyWith(
      query: query?.isNotEmpty == true ? query : state.search.query,
      filters: filters ?? state.search.filters,
      species: species ?? state.search.species,
    );
    final undoable = state.current is! Search &&
        (state.current as EntityDetails).id != query;
    final changed = _assign(
        state.copyWith(search: search).goTo(search, undoable: undoable));
    if (!changed) return;
    print('searchWith: $query, $species, $filters');
    print(state.search);
  }

  @override
  EnsemblNav build() => initialValue ?? EnsemblNav.initial;
}
