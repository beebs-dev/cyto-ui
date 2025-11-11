import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/alignment_view.dart';
import 'package:oligotool/api.dart';
import 'package:oligotool/sequence_database.dart';
import 'package:oligotool/sequence_editor.dart';
import 'package:toastification/toastification.dart';
import 'package:flutter_context_menu/flutter_context_menu.dart';

const double indentAmount = 8.0;

class SequenceBrowser extends ConsumerStatefulWidget {
  final double? width;

  const SequenceBrowser({super.key, this.width});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SequenceBrowserState();
}

class _SequenceBrowserState extends ConsumerState<SequenceBrowser> {
  Widget _buildSeq(BuildContext context, Sequence seq) =>
      BrowserSequence(seq: seq, indent: 0);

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

  Widget buildBrowserSeq(BuildContext context, Sequence seq, int indent) =>
      BrowserSequence(seq: seq, indent: indent);

  Set<String> expandedPaths = {};

  Widget buildBrowserDb(BuildContext context, String path, SequenceDb db,
      [int indent = 0]) {
    return BrowserDb(
      db: db,
      path: path,
      indent: indent,
      isVisible: (path) => expandedPaths.contains(path),
      toggleVisibility: (path) => setState(() {
        if (expandedPaths.contains(path)) {
          expandedPaths.remove(path);
        } else {
          expandedPaths.add(path);
        }
      }),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    //ref.invalidate(sequenceDatabaseNotifierProvider);
    await ref
        .read(sequenceDatabaseNotifierProvider.notifier)
        .load(context: context);
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(sequenceDatabaseNotifierProvider);
    return Container(
      width: widget.width,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Material(
            child: Column(
          children: [
            Container(
              color: Theme.of(context).cardColor,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      'Sequences',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium!
                          .copyWith(fontFamily: kFont),
                    ),
                  ),
                  Row(
                    children: [
                      Tooltip(
                        message: 'Add new sequence',
                        child: Material(
                          color: Theme.of(context).cardColor,
                          child: InkWell(
                            onTap: () async {
                              final seq = await _newSeq(context);
                              if (seq == null) return;
                              if (!context.mounted) return;
                              try {
                                await ref
                                    .read(sequenceDatabaseNotifierProvider
                                        .notifier)
                                    .addSequences(
                                      parseSequences(seq),
                                      context: context,
                                    );
                              } catch (e) {
                                print(
                                    'Unhandled exception adding sequence: $e');
                                rethrow;
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Icon(Icons.add,
                                  size: 16.0, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      Tooltip(
                        message: 'Refresh sequence database',
                        child: Material(
                          color: Theme.of(context).cardColor,
                          child: InkWell(
                            onTap: () => _refresh(context),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Icon(Icons.refresh,
                                  size: 16.0, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      Tooltip(
                        message: 'Collapse all folders',
                        child: Material(
                          color: Theme.of(context).cardColor,
                          child: InkWell(
                            onTap: () => setState(() => expandedPaths.clear()),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Icon(Icons.collections,
                                  size: 16.0, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
                child: SingleChildScrollView(
                    child: buildBrowserDb(context, '', db, -1))),
          ],
        )),
      ),
    );
  }
}

class BrowserDb extends ConsumerStatefulWidget {
  final int indent;
  final String path;
  final SequenceDb db;
  final bool Function(String) isVisible;
  final void Function(String) toggleVisibility;

  const BrowserDb({
    required this.indent,
    required this.path,
    required this.db,
    required this.isVisible,
    required this.toggleVisibility,
    super.key,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _BrowserDbState();
}

class _BrowserDbState extends ConsumerState<BrowserDb> {
  bool hovering = false;

  String get path => widget.path;

  SequenceDb get db => widget.db;

  int get indent => widget.indent;

  bool get visible => widget.isVisible(path);

  void showDbContextMenu(
    BuildContext context,
    String path,
    SequenceDb db,
    Offset position,
  ) async {
    final menu = ContextMenu(
      entries: <ContextMenuEntry>[
        MenuHeader(text: path),
        MenuItem(
          label: 'New Sequence',
          icon: Icons.add,
          onSelected: () => _editSeq(ref, context, '>$path/', false),
        ),
        const MenuDivider(),
        MenuItem(
          label: 'Copy All',
          icon: Icons.copy_all,
          onSelected: () async {
            final flattened = db.flattened();
            final fasta = flattened.fold('', (p, c) => '$p${c.fasta}\n\n');
            await Clipboard.setData(ClipboardData(text: fasta));
            if (!context.mounted) return;
            toastification.show(
              context: context,
              title: Text("Copied ${flattened.length} sequences to clipboard"),
              autoCloseDuration: const Duration(seconds: 2),
            );
          },
        ),
        MenuItem(
          label: 'Rename',
          icon: Icons.edit,
          onSelected: () {},
        ),
        MenuItem(
          label: 'Delete',
          icon: Icons.delete,
          onSelected: () async {},
        ),
        //const MenuDivider(),
      ],
      position: position,
      padding: const EdgeInsets.all(8.0),
    );
    await menu.show(context);
  }

  @override
  Widget build(BuildContext context) {
    final childIndent = widget.indent + 1;
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (path.isNotEmpty)
          MouseRegion(
            onEnter: (_) => setState(() => hovering = true),
            onExit: (_) => setState(() => hovering = false),
            child: GestureDetector(
              onSecondaryTapUp: (details) =>
                  showDbContextMenu(context, path, db, details.globalPosition),
              onLongPressStart: (details) =>
                  showDbContextMenu(context, path, db, details.globalPosition),
              child: InkWell(
                onTap: () => widget.toggleVisibility(path),
                child: Padding(
                  padding: EdgeInsets.only(left: max(indent * indentAmount, 0)),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                                visible
                                    ? Icons.keyboard_arrow_down
                                    : Icons.keyboard_arrow_right,
                                size: 16.0),
                            Text(
                              path.split('/').last,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(fontFamily: kFont),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: AnimatedOpacity(
                            opacity: hovering ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 140),
                            curve: Curves.easeInOut,
                            child: Text(
                              '${db.countSequences()} sequences',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(fontFamily: kFont, fontSize: 10.0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (path.isEmpty || visible)
          Column(children: [
            ...db.sequences.map((seq) => BrowserSequence(
                  seq: seq,
                  indent: childIndent,
                )),
            ...db.children
                .map((k, v) => MapEntry(
                    k,
                    BrowserDb(
                      path: '$path/$k',
                      db: v,
                      indent: childIndent,
                      isVisible: (path) => widget.isVisible(path),
                      toggleVisibility: widget.toggleVisibility,
                    )))
                .values,
          ]),
      ],
    );
  }
}

class BrowserSequence extends ConsumerStatefulWidget {
  final int indent;
  final Sequence seq;

  const BrowserSequence({required this.seq, required this.indent, super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _BrowserSequenceState();
}

class _BrowserSequenceState extends ConsumerState<BrowserSequence> {
  bool hovering = false;

  Sequence get seq => widget.seq;

  Future<void> showSeqContextMenu(
      BuildContext context, Sequence seq, Offset position) async {
    final menu = ContextMenu(
      entries: <ContextMenuEntry>[
        MenuHeader(text: '>${seq.id}'),
        MenuItem(
          label: 'Modify',
          icon: Icons.edit,
          onSelected: () => _editSeq(ref, context, seq.fasta, true),
        ),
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

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => hovering = true),
      onExit: (_) => setState(() => hovering = false),
      child: GestureDetector(
          onSecondaryTapUp: (details) =>
              showSeqContextMenu(context, seq, details.globalPosition),
          onLongPressStart: (details) =>
              showSeqContextMenu(context, seq, details.globalPosition),
          child: InkWell(
            onTap: () => _editSeq(ref, context, seq.fasta, true),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding:
                      EdgeInsets.only(left: widget.indent * indentAmount + 16),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Text(
                      seq.id.split("/").last,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall!
                          .copyWith(fontFamily: kFont),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: AnimatedOpacity(
                    opacity: hovering ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 140),
                    curve: Curves.easeInOut,
                    child: Row(
                      children: [
                        Text(
                          'DNA',
                          style:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    fontFamily: kFont,
                                    fontSize: 10.0,
                                    color: Colors.blue,
                                  ),
                        ),
                        _buildSeparator(),
                        Text(
                          '${seq.data.length} bp',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall!
                              .copyWith(fontFamily: kFont, fontSize: 10.0),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )),
    );
  }
}

Future<String?> _newSeq(BuildContext context,
    {String? initialText, bool isEditPrompt = true}) async {
  return await showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(isEditPrompt ? 'Edit Sequence' : 'New Sequence(s)'),
        content: IntrinsicWidth(
          child: IntrinsicHeight(
            child: SequenceEditor(initialText: initialText),
          ),
        ),
      );
    },
  );
}

void _editSeq(WidgetRef ref, BuildContext context, String input,
    bool isEditPrompt) async {
  final seq =
      await _newSeq(context, initialText: input, isEditPrompt: isEditPrompt);
  if (seq == null) return;
  if (!context.mounted) return;
  final parsed = parseSequences(seq);
  await ref
      .read(sequenceDatabaseNotifierProvider.notifier)
      .addSequences(parsed, context: context);
}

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
