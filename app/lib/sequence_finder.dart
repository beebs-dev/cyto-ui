import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/alignment_view.dart';
import 'package:oligotool/api.dart';
import 'package:oligotool/sequence_database.dart';
import 'package:oligotool/sequence_editor.dart';

class SequenceFinder extends ConsumerStatefulWidget {
  const SequenceFinder({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SequenceFinderState();
}

class _SequenceFinderState extends ConsumerState<SequenceFinder> {
  final searchController = TextEditingController();
  String searchText = '';

  Future<String?> _newSeq(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('New Sequence(s)'),
          content: IntrinsicWidth(
            child: IntrinsicHeight(
              child: SequenceEditor(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLeaf(BuildContext context, Sequence seq) => Card(
        child: InkWell(
          onTap: () {
            if (!context.mounted) return;
            Navigator.of(context).pop('>${seq.id}');
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  seq.id.split('/').lastOrNull ?? 'Unnamed Sequence',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(fontFamily: kFont),
                ),
                Opacity(
                  opacity: 0.5,
                  child: Text(
                    '${seq.data.length} bp',
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          fontFamily: kFont,
                          fontSize: 10.0,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _buildBranch(BuildContext context, List<String> path, SequenceDb db) =>
      Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () {
                Navigator.of(context).pop('>${path.join('/')}/');
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  path.last,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(fontFamily: kFont),
                ),
              ),
            ),
            ...db.sequences.map((seq) => _buildLeaf(context, seq)),
            ...db.children.entries.map(
              (entry) => _buildBranch(
                context,
                [...path, entry.key],
                entry.value,
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(sequenceDatabaseNotifierProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: searchController,
            autofocus: true,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: 'Search for a sequence...',
            ),
            onChanged: (value) => setState(() {
              searchText = value.trim();
            }),
          ),
        ),
        Expanded(
            child: db.sequences.isEmpty && db.children.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Opacity(
                          opacity: 0.5,
                          child: Text(
                              'No sequences. Press the "+" button below to add a new sequence.')),
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...db.sequences
                            .where((seq) =>
                                searchText.isEmpty ||
                                seq.id.contains(searchText) == true)
                            .map((seq) => _buildLeaf(context, seq)),
                        ...db.children
                            .map((k, v) =>
                                MapEntry(k, _buildBranch(context, [k], v)))
                            .values,
                      ],
                    ),
                  )),
        Tooltip(
          message: 'Add new sequence',
          child: InkWell(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(Icons.add_circle_outline,
                  color: Theme.of(context).primaryColorLight),
            ),
            onTap: () async {
              final raw = await _newSeq(context);
              if (!context.mounted) return;
              if (!ref.context.mounted) return;
              if (raw == null) return;
              final seqs = parseSequences(raw);
              await ref
                  .read(sequenceDatabaseNotifierProvider.notifier)
                  .addSequences(seqs, context: context);
              if (!context.mounted) return;
              if (seqs.length == 1) {
                Navigator.of(context).pop('>${seqs.first.id}');
              }
            },
          ),
        )
      ],
    );
  }
}
