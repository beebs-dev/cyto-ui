import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/bioutil.dart';
import 'package:oligotool/ensembl/ensembl.dart' as ensembl;
import 'package:oligotool/ensembl_nav.dart';
import 'package:pie_chart/pie_chart.dart';
import 'package:toastification/toastification.dart';

class EnsemblTranscriptPage extends ConsumerStatefulWidget {
  final String id;

  const EnsemblTranscriptPage(this.id, {super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _EnsemblTranscriptPageState();
}

class _EnsemblTranscriptPageState extends ConsumerState<EnsemblTranscriptPage> {
  ensembl.SequenceType _tab = ensembl.SequenceType.cdna;

  Widget _buildParentSection(BuildContext context, String parentId) {
    return ref.watch(ensembl.lookupProvider(id: parentId)).when(
          data: (info) {
            if (info is! ensembl.GeneInfo) {
              return Text('Unexpected parent type: ${info.runtimeType}');
            }
            return Material(
              color: Theme.of(context).cardColor,
              child: InkWell(
                onTap: () => ref
                    .read(ensemblNavNotifierProvider.notifier)
                    .goTo(EntityDetails(info.id)),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Parent: ${info.displayName}'),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2, left: 8),
                        child: Text(
                          info.id,
                          style:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: Colors.grey.withAlpha(192),
                                    fontSize: 12,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Text(
            'Error loading parent info: $error',
            style: TextStyle(color: Colors.red),
          ),
        );
    //return Text('Parent: ${parentId}');
  }

  Widget _buildInfoSection(BuildContext context, ensembl.TranscriptInfo info) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Container(
        color: Theme.of(context).cardColor,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Species: ${info.species}'),
              _buildParentSection(context, info.parent),
              Text('Start: ${info.start}'),
              Text('End: ${info.end}'),
              Text('Length: ${info.length}'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSequenceAnalysis(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Container(
        width: 200,
        height: 200,
        color: Theme.of(context).cardColor,
        child: ref
            .watch(ensembl.getSequenceProvider(id: widget.id, type: _tab))
            .when(
              data: (sequence) => Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Tooltip(
                    message: 'Number of base pairs in $_tab sequence',
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Center(
                        child: Text(
                          '${sequence.length} bp',
                          style:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: Colors.grey,
                                    fontSize: 11.0,
                                  ),
                        ),
                      ),
                    ),
                  ),
                  PieChart(
                    dataMap: calcPieChart([sequence]),
                    colorList: 'ATGC'.split('').map(colorForBase).toList(),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Icon(Icons.error_outline,
                    color: Colors.grey.withAlpha(128)),
              ),
            ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ensembl.TranscriptInfo info,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildInfoSection(context, info),
                IntrinsicHeight(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SequenceTabs(
                          info,
                          tab: _tab,
                          onTabChange: (tab) => setState(() => _tab = tab),
                        ),
                      ),
                      _buildSequenceAnalysis(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ref.watch(ensembl.lookupTranscriptProvider(id: widget.id)).when(
          data: (info) => _buildBody(context, info),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Text('Error loading transcript data: $error',
                style: TextStyle(color: Colors.red)),
          ),
        );
  }
}

class SequenceTabs extends ConsumerStatefulWidget {
  final ensembl.TranscriptInfo info;
  final ensembl.SequenceType tab;
  final void Function(ensembl.SequenceType) onTabChange;

  const SequenceTabs(
    this.info, {
    super.key,
    required this.tab,
    required this.onTabChange,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SequenceTabsState();
}

class _SequenceTabsState extends ConsumerState<SequenceTabs> {
  ensembl.SequenceType get _tab => widget.tab;

  void _onCopySequence(BuildContext context, String sequence) async {
    try {
      final fasta = '>${widget.info.id}\n$sequence\n';
      await Clipboard.setData(ClipboardData(text: fasta));
      if (!context.mounted) return;
      toastification.show(
        context: context,
        title:
            Text("Copied $_tab sequence for '${widget.info.id}' to clipboard"),
        autoCloseDuration: const Duration(seconds: 2),
      );
    } catch (err) {
      toastification.show(
        context: context,
        title:
            Text("Error copying $_tab sequence for '${widget.info.id}': $err"),
        autoCloseDuration: const Duration(seconds: 2),
      );
    }
  }

  Widget _buildBasePairs(BuildContext context, String sequence) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Wrap(
          children: sequence
              .split('')
              .map((b) => Text(b,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: colorForBase(b),
                      )))
              .toList(),
        ),
      );

  Widget _buildSequence(BuildContext context) => ref
      .watch(ensembl.getSequenceProvider(id: widget.info.id, type: _tab))
      .when(
        data: (sequence) => SingleChildScrollView(
          child: _buildBasePairs(context, sequence),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text(
              error is ensembl.SequenceNotFoundException
                  ? 'Transcript does not have a $_tab sequence.'
                  : 'Error loading sequence: $error',
              style: TextStyle(color: Colors.red)),
        ),
      );

  Widget _buildTab(
    BuildContext context,
    String name,
    ensembl.SequenceType type,
  ) {
    return Material(
      color: _tab == type
          ? Theme.of(context).colorScheme.primaryContainer
          : Colors.transparent,
      child: InkWell(
        onTap: () => widget.onTabChange(type),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Text(
            name,
            style: Theme.of(context).textTheme.bodyMedium!,
          ),
        ),
      ),
    );
  }

  Widget _buildAddToDatasetButton(BuildContext context, String? sequence) {
    final sequenceAvailable = sequence != null;
    return Tooltip(
      message: 'Save $_tab sequence to dataset',
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Material(
          color: Theme.of(context).cardColor,
          child: InkWell(
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(
                Icons.save_alt_outlined,
                color: sequenceAvailable ? null : Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCopyButton(BuildContext context, String? sequence) {
    final sequenceAvailable = sequence != null;
    return Tooltip(
      message: sequenceAvailable
          ? 'Copy $_tab sequence to clipboard'
          : 'No $_tab sequence available',
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Material(
          color: Theme.of(context).cardColor,
          child: InkWell(
            onTap: sequenceAvailable
                ? () => _onCopySequence(context, sequence)
                : null,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(
                Icons.copy,
                color: sequenceAvailable ? null : Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sequence = ref
        .watch(ensembl.getSequenceProvider(id: widget.info.id, type: _tab))
        .whenOrNull(data: (seq) => seq);
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Container(
        color: Theme.of(context).cardColor,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildTab(
                          context, 'Genomic', ensembl.SequenceType.genomic),
                      _buildTab(context, 'cDNA', ensembl.SequenceType.cdna),
                      _buildTab(context, 'CDS', ensembl.SequenceType.cds),
                      _buildTab(
                          context, 'Protein', ensembl.SequenceType.protein),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildAddToDatasetButton(context, sequence),
                      _buildCopyButton(context, sequence),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              height: 200,
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: _buildSequence(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
