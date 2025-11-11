import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/ensembl/ensembl.dart' as ensembl;
import 'package:oligotool/ensembl_nav.dart';

class EnsemblGenePage extends ConsumerWidget {
  final String id;

  const EnsemblGenePage(this.id, {super.key});

  Widget _buildResult(BuildContext context, ensembl.GeneInfo info) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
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
                  Text('Bio Type: ${info.bioType}'),
                  Text('Description: ${info.description}'),
                  Text('Canonical Transcript: ${info.canonicalTranscript}'),
                  Text('Source: ${info.source}'),
                  Text('Strand: ${info.strand}'),
                  Text('Logic Name: ${info.logicName}'),
                  Text('Seq Region Name: ${info.seqRegionName}'),
                  Text('Start: ${info.start}'),
                  Text('End: ${info.end}'),
                  Text('Version: ${info.version}'),
                ],
              ),
            ),
          ),
        ),
        if (info.transcripts != null)
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: Container(
              color: Theme.of(context).cardColor,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      '${info.transcripts!.length} Transcript(s)',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: info.transcripts!
                          .asMap()
                          .entries
                          .map((m) => _TranscriptResult(m.key, m.value))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildResultArea(BuildContext context, WidgetRef ref) =>
      SingleChildScrollView(
        child: ref.watch(ensembl.lookupGeneProvider(id: id)).when(
              data: (info) => _buildResult(context, info),
              error: (error, stack) => Center(
                child: Text(
                  'Error loading gene data: $error',
                  style: TextStyle(color: Colors.red),
                ),
              ),
              loading: () => Center(child: CircularProgressIndicator()),
            ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildResultArea(context, ref)),
      ],
    );
  }
}

class _TranscriptResult extends ConsumerWidget {
  final int i;
  final ensembl.TranscriptInfo info;

  const _TranscriptResult(this.i, this.info);

  void _onTap(WidgetRef ref) => ref
      .read(ensemblNavNotifierProvider.notifier)
      .goTo(EntityDetails(info.id));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: InkWell(
        onTap: () => _onTap(ref),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Text('${i + 1}. '),
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(info.displayName),
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0, bottom: 2.0),
                        child: Text(
                          info.id,
                          style:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: Colors.grey,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${info.length} bp',
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
