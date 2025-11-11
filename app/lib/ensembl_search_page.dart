import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/ensembl/ensembl.dart' as ensembl;
import 'package:oligotool/ensembl_nav.dart';

class EnsemblSearchPage extends ConsumerStatefulWidget {
  const EnsemblSearchPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _EnsemblSearchPageState();
}

class _EnsemblSearchPageState extends ConsumerState<EnsemblSearchPage> {
  late ScrollController _scrollController;

  set species(String? value) =>
      ref.read(ensemblNavNotifierProvider.notifier).searchWith(species: value);

  set filters(ensembl.SearchFilterSettings value) =>
      ref.read(ensemblNavNotifierProvider.notifier).searchWith(filters: value);

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildSpeciesSelector(BuildContext context) {
    return Expanded(
      flex: 3,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Material(
          color: Theme.of(context).cardColor,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Species',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(fontSize: 10.0),
                ),
                DropdownButton(
                  isDense: true,
                  isExpanded: true,
                  value: ref.watch(ensemblNavNotifierProvider
                      .select((nav) => nav.search.species)),
                  items: ref
                      .watch(ensembl.listSpeciesProvider(hideStrainInfo: true))
                      .map((s) => DropdownMenuItem(
                            value: s.name,
                            child: Text(s.displayName),
                          ))
                      .toList(),
                  onChanged: (value) => species = value,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQueryArea(BuildContext context) => IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSpeciesSelector(context),
          ],
        ),
      );

  Widget _buildFilterSelector(BuildContext context, String displayName,
          bool value, void Function() onToggle) =>
      Expanded(
        flex: 2,
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Material(
            color: Theme.of(context).cardColor,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Checkbox(
                      visualDensity: VisualDensity.compact,
                      value: value,
                      onChanged: (_) => onToggle(),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Text(displayName),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildFilterSelectorArea(BuildContext context) {
    final filters =
        ref.read(ensemblNavNotifierProvider.select((s) => s.search.filters));
    return IntrinsicHeight(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSpeciesSelector(context),
          _buildFilterSelector(
              context,
              'Genes',
              filters.showGenes,
              () => this.filters =
                  filters.copyWith(showGenes: !filters.showGenes)),
          _buildFilterSelector(
              context,
              'Transcripts',
              filters.showTranscripts,
              () => this.filters =
                  filters.copyWith(showTranscripts: !filters.showTranscripts)),
          _buildFilterSelector(
              context,
              'Proteins',
              filters.showProteins,
              () => this.filters =
                  filters.copyWith(showProteins: !filters.showProteins)),
          _buildFilterSelector(
              context,
              'Others',
              filters.showOthers,
              () => this.filters =
                  filters.copyWith(showOthers: !filters.showOthers)),
        ],
      ),
    );
  }

  void _onNavigateToResult(ensembl.Entity result) => ref
      .read(ensemblNavNotifierProvider.notifier)
      .goTo(EntityDetails(result.id));

  Widget _buildResultsArea(BuildContext context) {
    final search =
        ref.watch(ensemblNavNotifierProvider.select((nav) => nav.search));
    final query = search.query;
    if (query.isEmpty) {
      return const Center(
        child: Text('Enter a search term to see results.'),
      );
    }
    final species = search.species;
    if (species.isEmpty) {
      return const Center(
        child: Text('Select a species to see results.'),
      );
    }
    final filters = search.filters;
    return ref
        .watch(ensembl.searchProvider(
          query: query,
          species: species,
          filters: filters,
        ))
        .when(
          data: (data) {
            if (filters.isHideAll) {
              return const Center(
                child: Text(
                    'No results found. Please enable at least one filter.'),
              );
            }
            if (data.isEmpty) {
              return const Center(
                child: Text('No results found.'),
              );
            }
            return Padding(
              padding: const EdgeInsets.all(4.0),
              child: ListView.builder(
                controller: _scrollController,
                itemCount: data.length,
                prototypeItem:
                    ListTile(title: Text('ID'), subtitle: Text('Type')),
                itemBuilder: (context, index) {
                  final result = data[index];
                  return SearchResult(
                    result,
                    onTap: () => _onNavigateToResult(result),
                  );
                },
              ),
            );
          },
          error: (error, stackTrace) {
            return Center(
              child: Text(
                'Error: $error',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
        );
  }

  Widget _buildFooterArea(BuildContext context) {
    final (query, species) = ref.watch(ensemblNavNotifierProvider
        .select((nav) => (nav.search.query, nav.search.species)));
    final numResults = query.isNotEmpty && species.isNotEmpty
        ? ref
            .watch(ensembl
                .searchProvider(query: query, species: species)
                .select((r) => r.whenData((d) => d.length)))
            .when(
              data: (data) => data,
              loading: () => null,
              error: (error, stackTrace) => null,
            )
        : null;
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Container(
        color: Theme.of(context).cardColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (numResults != null)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  '$numResults results',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 10.0,
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //_buildQueryArea(context),
        _buildFilterSelectorArea(context),
        Expanded(child: _buildResultsArea(context)),
        _buildFooterArea(context),
      ],
    );
  }
}

class SearchResult extends StatelessWidget {
  final ensembl.Entity result;
  final void Function() onTap;

  const SearchResult(
    this.result, {
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (result.type == 'gene') {
      return GeneSearchResult(result, onTap: onTap);
    }
    return ListTile(
      title: Text(result.id),
      subtitle: Text(result.type),
      tileColor: Theme.of(context).cardColor,
      onTap: onTap,
    );
  }
}

class GeneSearchResult extends ConsumerWidget {
  final ensembl.Entity result;
  final void Function() onTap;

  const GeneSearchResult(
    this.result, {
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(ensembl.lookupGeneProvider(id: result.id));
    final style = Theme.of(context).textTheme.bodyLarge!;
    return ListTile(
      title: info.maybeWhen(
        data: (info) => Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              info.displayName,
              style: style,
            ),
            SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 2.0),
              child: Text(
                result.id,
                style: style.copyWith(
                  fontSize: 10.0,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
        orElse: () => Text(
          result.id,
          style: style,
        ),
      ),
      subtitle: info.when(
        data: (info) => Text(
          '${result.type} • ${info.bioType} • ${info.transcripts?.length} transcript(s)',
          style: style.copyWith(fontSize: 10.0, color: Colors.grey),
        ),
        error: (error, stackTrace) => Text(
          'Error: $error',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        loading: () => const Text('Gene • Loading info...'),
      ),
      tileColor: Colors.black.withAlpha(64),
      onTap: onTap,
    );
  }
}
