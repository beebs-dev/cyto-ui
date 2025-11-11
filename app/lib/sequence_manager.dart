import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/alignment_view.dart';
import 'package:oligotool/api.dart';
import 'package:oligotool/bioutil.dart';
import 'package:oligotool/sequence_database.dart';
import 'package:oligotool/sequence_editor.dart';
import 'package:toastification/toastification.dart';
import 'package:flutter_context_menu/flutter_context_menu.dart';

class SequenceManager extends ConsumerStatefulWidget {
  const SequenceManager({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SequenceManagerState();
}

class _SequenceManagerState extends ConsumerState<SequenceManager> {
  Widget _buildSeparator() => Padding(
        padding: const EdgeInsets.all(4.0),
        child: Container(
          width: 3.0,
          height: 3.0,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(1.5),
            color: Colors.white.withAlpha(128),
          ),
        ),
      );

  void _editSeq(BuildContext context, Sequence input) async {
    final seq = await _newSeq(context, initialText: input.fasta);
    if (seq == null) return;
    if (!context.mounted) return;
    final parsed = parseSequences(seq);
    await ref
        .read(sequenceDatabaseNotifierProvider.notifier)
        .addSequences(parsed, context: context);
  }

  Future<void> showSeqContextMenu(
      BuildContext context, Sequence seq, Offset position) async {
    final menu = ContextMenu(
      entries: <ContextMenuEntry>[
        MenuHeader(text: '>${seq.id}'),
        MenuItem(
          label: 'Copy',
          icon: Icons.copy,
          onSelected: () async {
            await Clipboard.setData(ClipboardData(text: seq.fasta));
            if (!context.mounted) return;
            toastification.show(
              context: context,
              title: Text("Copied '${seq.id}' to clipboard"),
              autoCloseDuration: const Duration(seconds: 2),
            );
          },
        ),
        MenuItem(
          label: 'Edit',
          icon: Icons.edit,
          onSelected: () => _editSeq(context, seq),
        ),
        MenuItem(
          label: 'Delete',
          icon: Icons.delete,
          onSelected: () async {
            if (!context.mounted) return;
            await ref
                .read(sequenceDatabaseNotifierProvider.notifier)
                .removeSequence(seq.id, context: context);
            if (!context.mounted) return;
            toastification.show(
              context: context,
              title: Text('1 sequence deleted: ${seq.id}'),
              autoCloseDuration: const Duration(seconds: 2),
            );
          },
        ),
        //const MenuDivider(),
      ],
      position: position,
      padding: const EdgeInsets.all(8.0),
    );

    await menu.show(context);
  }

  Widget _buildSeq(BuildContext context, Sequence seq) => GestureDetector(
        onSecondaryTapUp: (details) =>
            showSeqContextMenu(context, seq, details.globalPosition),
        onLongPressStart: (details) =>
            showSeqContextMenu(context, seq, details.globalPosition),
        child: Card(
            child: InkWell(
          onTap: () => _editSeq(context, seq),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      seq.id,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge!
                          .copyWith(fontFamily: kFont),
                    ),
                    Opacity(
                      opacity: 0.5,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            seq.type.toString(),
                            style:
                                Theme.of(context).textTheme.bodySmall!.copyWith(
                                      fontFamily: kFont,
                                      color: seq.type.color,
                                    ),
                          ),
                          _buildSeparator(),
                          Text(
                            '${seq.data.length} bp',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(fontFamily: kFont),
                          ),
                          _buildSeparator(),
                          Text(
                            'Tm ${calculateTm(seq.data, strict: false)}°C',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(fontFamily: kFont),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                        children: seq.data
                            .split('')
                            .map((base) => Text(
                                  base,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall!
                                      .copyWith(
                                        fontFamily: kFont,
                                        color: colorForBase(base),
                                      ),
                                ))
                            .toList()),
                  ),
                ),
              ],
            ),
          ),
        )),
      );

  Widget buildDb(BuildContext context, String name, SequenceDb db) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...db.sequences.map((seq) => _buildSeq(context, seq)),
        ...db.children
            .map((k, v) => MapEntry(k, buildDb(context, k, v)))
            .values,
      ],
    );
  }

  Widget buildInner(BuildContext context) {
    final db = ref.watch(sequenceDatabaseNotifierProvider);
    return db.sequences.isEmpty && db.children.isEmpty
        ? Center(child: const Text('No sequences available'))
        : SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: buildDb(context, '/', db),
            ),
          );
  }

  Future<String?> _newSeq(BuildContext context, {String? initialText}) async {
    return await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title:
              Text(initialText == null ? 'New Sequence(s)' : 'Edit Sequence'),
          content: IntrinsicWidth(
            child: IntrinsicHeight(
              child: SequenceEditor(initialText: initialText),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      buildInner(context),
      Padding(
        padding: const EdgeInsets.fromLTRB(0, 0, 16, 16),
        child: Align(
          alignment: Alignment.bottomRight,
          child: FloatingActionButton(
            onPressed: () async {
              final seq = await _newSeq(context);
              if (seq == null) return;
              if (!context.mounted) return;
              final parsed = parseSequences(seq);
              await ref
                  .read(sequenceDatabaseNotifierProvider.notifier)
                  .addSequences(parsed, context: context);
              if (parsed.isEmpty) return;
              if (!context.mounted) return;
              toastification.show(
                context: context,
                title: Text('Created ${parsed.length} sequence(s)'),
                autoCloseDuration: const Duration(seconds: 2),
              );
            },
            tooltip: 'Add Sequence',
            child: const Icon(Icons.add),
          ),
        ),
      ),
    ]);
  }
}
