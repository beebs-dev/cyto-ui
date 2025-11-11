import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/ensembl_nav.dart';
import 'package:oligotool/util.dart';
import 'package:oligotool/ensembl/ensembl.dart' as ensembl;

class EnsemblNavBar extends ConsumerStatefulWidget {
  const EnsemblNavBar({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => EnsemblNavBarState();
}

class EnsemblNavBarState extends ConsumerState<EnsemblNavBar> {
  late TextEditingController _searchController;
  final _keyboardFocusNode = FocusNode();
  bool _editingSearchQuery = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _keyboardFocusNode.addListener(_keyboardListener);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _searchController.dispose();
    _keyboardFocusNode
      ..removeListener(_keyboardListener)
      ..dispose();
    super.dispose();
  }

  Timer? _timer;

  void _keyboardListener() {
    if (_keyboardFocusNode.hasFocus) {
      // Set a timer for a second, then ensure we're looking at the search page.
      _timer?.cancel();
      _timer = Timer(const Duration(seconds: 1), () {
        if (!mounted) return;
        ref.read(ensemblNavNotifierProvider.notifier).goToSearch();
      });
      return;
    }
    // Clear the search query if it was automatically set by the search bar.
    _timer?.cancel();
    if (!_editingSearchQuery) return;
    setState(() => _editingSearchQuery = false);
  }

  void _onBack(WidgetRef ref) =>
      ref.read(ensemblNavNotifierProvider.notifier).goBack();

  void _onNext(WidgetRef ref) =>
      ref.read(ensemblNavNotifierProvider.notifier).goNext();

  void _onClose(WidgetRef ref) =>
      ref.read(ensemblNavNotifierProvider.notifier).close();

  Widget _buildNav(BuildContext context, WidgetRef ref) {
    if (_editingSearchQuery ||
        ref.watch(ensemblNavNotifierProvider
            .select((nav) => nav.current is Search))) {
      return EnsemblSearchQueryTextField(
        keyboardFocusNode: _keyboardFocusNode,
        controller: _searchController,
      );
    }
    final nav = ref.watch(ensemblNavNotifierProvider);
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EnsemblNavElement(nav.current),
        Expanded(
          child: GestureDetector(
            onTap: () {
              final current = nav.current;
              if (current is! EntityDetails) return;
              setState(() {
                //if (current.result.type == 'gene') {
                //  _searchController.text = ref
                //      .read(ensembl.lookupGeneProvider(id: current.result.id))
                //      .maybeWhen(
                //        data: (info) => info.displayName,
                //        orElse: () => current.result.id,
                //      );
                //} else {
                _searchController.text = ref.read(ensembl
                        .lookupProvider(id: current.id)
                        .select((info) => info.whenOrNull(data: (info) {
                              if (info is ensembl.GeneInfo) {
                                return info.displayName;
                              }
                              if (info is ensembl.TranscriptInfo) {
                                return info.id;
                              }
                              return null;
                            }))) ??
                    current.id;
                _editingSearchQuery = true;
              });
            },
            child: Container(
              color: Theme.of(context).cardColor,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final (back, next) = ref.watch(ensemblNavNotifierProvider.select(
      (nav) => (nav.back, nav.next),
    ));
    return IntrinsicHeight(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: Tooltip(
              message: 'Back  (${altKey(Theme.of(context))}+🡄)',
              child: AspectRatio(
                aspectRatio: 1.0,
                child: Material(
                  color: Theme.of(context).cardColor,
                  child: InkWell(
                    onTap: back.isNotEmpty ? () => _onBack(ref) : null,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Icon(
                        Icons.navigate_before,
                        color: back.isNotEmpty
                            ? null
                            : Theme.of(context).disabledColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: Tooltip(
              message: 'Next  (${altKey(Theme.of(context))}+🡆)',
              child: AspectRatio(
                aspectRatio: 1.0,
                child: Material(
                  color: Theme.of(context).cardColor,
                  child: InkWell(
                    onTap: next.isNotEmpty ? () => _onNext(ref) : null,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Icon(
                        Icons.navigate_next,
                        color: next.isNotEmpty
                            ? null
                            : Theme.of(context).disabledColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Container(
                color: Theme.of(context).cardColor,
                child: _buildNav(context, ref),
              ),
            ),
          ),

          ///Padding(
          ///  padding: const EdgeInsets.all(4.0),
          ///  child: Tooltip(
          ///    message: 'Close (${altKey(Theme.of(context))}+X)',
          ///    child: AspectRatio(
          ///      aspectRatio: 1.0,
          ///      child: Material(
          ///        color: Theme.of(context).cardColor,
          ///        child: InkWell(
          ///          onTap: () => _onClose(ref),
          ///          child: Padding(
          ///            padding: const EdgeInsets.all(16.0),
          ///            child: Icon(Icons.close),
          ///          ),
          ///        ),
          ///      ),
          ///    ),
          ///  ),
          ///),
        ],
      ),
    );
  }
}

class EnsemblGeneNavElement extends ConsumerWidget {
  final String id;

  const EnsemblGeneNavElement({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style =
        Theme.of(context).textTheme.titleMedium!.copyWith(fontSize: 16);
    return Material(
      color: Theme.of(context).cardColor,
      child: InkWell(
        onTap: () => ref
            .read(ensemblNavNotifierProvider.notifier)
            .goTo(EntityDetails(id)),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: ref.watch(ensembl.lookupProvider(id: id)).when(
                  data: (info) {
                    // Use the lookupProvider instead of geneLookupProvider to take
                    // better advantage of caching. If the cache is missed, less
                    // data is returned, which is great because less is needed.
                    if (info is! ensembl.GeneInfo) {
                      throw UnimplementedError(
                          'Unreachable branch detected. Expected gene, got ${info.runtimeType}');
                    }
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Gene: ${info.displayName}', style: style),
                        SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(info.id,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(
                                    color: Colors.grey.withAlpha(192),
                                    fontSize: 12,
                                  )),
                        ),
                      ],
                    );
                  },
                  error: (error, stackTrace) => Text('Error: $error',
                      style: style.copyWith(color: Colors.red)),
                  loading: () => Text('Loading...',
                      style: style.copyWith(color: Colors.grey)),
                ),
          ),
        ),
      ),
    );
  }
}

class EnsemblTranscriptNavElement extends ConsumerWidget {
  final String id;
  final int? version;

  const EnsemblTranscriptNavElement({
    super.key,
    required this.id,
    this.version,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefix = 'Transcript: ';
    var text = id;
    if (version != null) text += '.$version';
    final info = ref.watch(ensembl.lookupTranscriptProvider(id: id));
    return Material(
        color: Theme.of(context).cardColor,
        child: InkWell(
            onTap: () => ref
                .read(ensemblNavNotifierProvider.notifier)
                .goTo(EntityDetails(id)),
            child: Center(
                child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(prefix +
                      (info.whenOrNull(data: (info) => info.displayName) ??
                          text)),
                  SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(info.whenOrNull(data: (info) => info.id) ?? '',
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              color: Colors.grey.withAlpha(192),
                              fontSize: 12,
                            )),
                  ),
                ],
              ),
            ))));
  }
}

class EnsemblNavElement extends ConsumerWidget {
  final NavHistory history;

  const EnsemblNavElement(this.history, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = history;
    if (h is Search) {
      // This should never be shown anyway.
      return const Placeholder();
    }
    if (h is EntityDetails) {
      return ref.watch(ensembl.lookupProvider(id: h.id)).when(
            data: (info) {
              if (info is ensembl.GeneInfo) {
                return EnsemblGeneNavElement(id: info.id);
              }
              if (info is ensembl.TranscriptInfo) {
                return Row(
                  children: [
                    EnsemblGeneNavElement(id: info.parent),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Icon(Icons.navigate_next),
                    ),
                    EnsemblTranscriptNavElement(
                      id: info.id,
                      version: info.version,
                    ),
                  ],
                );
              }
              throw UnimplementedError(
                  'Navigation to ${info.runtimeType} is not implemented');
            },
            error: (error, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Error loading entity details: $error',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
            loading: () => Container(
                child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Loading ${h.id}',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ),
            )),
          );
    }
    return const Text('Unknown Navigation History');
  }
}

class EnsemblSearchQueryTextField extends ConsumerStatefulWidget {
  final FocusNode? keyboardFocusNode;
  final TextEditingController? controller;

  const EnsemblSearchQueryTextField({
    super.key,
    this.keyboardFocusNode,
    this.controller,
  });

  @override
  ConsumerState<EnsemblSearchQueryTextField> createState() =>
      _EnsemblSearchQueryTextFieldState();
}

class _EnsemblSearchQueryTextFieldState
    extends ConsumerState<EnsemblSearchQueryTextField> {
  late TextEditingController _controller;
  Timer? _timer;
  bool _dispose = true;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _dispose = false;
      _controller = widget.controller!;
    } else {
      _controller = TextEditingController();
    }
    _controller.addListener(_onQueryChanged);
  }

  @override
  void dispose() {
    _stopTimer();
    _controller.removeListener(_onQueryChanged);
    if (_dispose) _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    if (!mounted) return;
    _startTimer();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1000), _onTimer);
  }

  void _onTimer() {
    _notifyChanged(_controller.text.trim());
  }

  void _notifyChanged(String query) {
    if (!mounted) return;
    if (query.isEmpty) return;
    ref.read(ensemblNavNotifierProvider.notifier).searchWith(query: query);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: TextField(
          autofocus: true,
          focusNode: widget.keyboardFocusNode,
          decoration: InputDecoration(
            labelText: 'Query',
            labelStyle: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
            border: OutlineInputBorder(),
            hintText: 'Search for a gene, transcript, or protein',
            isDense: true,
            // remove the padding
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            // remove the border
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.onSurface.withAlpha(128),
              ),
            ),
          ),
          controller: _controller,
        ),
      ),
    );
  }
}
