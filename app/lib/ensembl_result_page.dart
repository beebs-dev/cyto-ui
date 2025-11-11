import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/ensembl/ensembl.dart' as ensembl;
import 'package:oligotool/ensembl_gene_page.dart';
import 'package:oligotool/ensembl_transcript_page.dart';

class EnsemblResultPage extends ConsumerWidget {
  final String id;

  const EnsemblResultPage(
    this.id, {
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(ensembl.lookupProvider(id: id)).when(
          data: (info) {
            if (info is ensembl.GeneInfo) {
              return EnsemblGenePage(info.id);
            }
            if (info is ensembl.TranscriptInfo) {
              return EnsemblTranscriptPage(info.id);
            }
            return Center(
              child: Text(
                'Displaying results for ${info.runtimeType} is not implemented',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Colors.red,
                      fontSize: 16,
                    ),
              ),
            );
          },
          error: (error, stack) => Center(
            child: Text(
              'Error loading entity details: $error',
              style: TextStyle(color: Colors.red),
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        );
  }
}
