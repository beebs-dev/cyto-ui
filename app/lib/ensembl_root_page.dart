import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/ensembl/ensembl.dart' as ensembl;
import 'package:oligotool/ensembl_nav.dart';
import 'package:oligotool/ensembl_nav_bar.dart';
import 'package:oligotool/ensembl_result_page.dart';
import 'package:oligotool/ensembl_search_page.dart';

class EnsemblRootPage extends ConsumerStatefulWidget {
  const EnsemblRootPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _EnsemblRootPageState();
}

class _EnsemblRootPageState extends ConsumerState<EnsemblRootPage> {
  Widget Function(BuildContext context)? _childOverride;

  set childOverride(Widget Function(BuildContext context) childOverride) {
    if (!mounted) return;
    setState(() => _childOverride = childOverride);
  }

  Widget _buildContent(BuildContext context) {
    if (_childOverride != null) return _childOverride!(context);
    final (current, query) = ref.watch(ensemblNavNotifierProvider
        .select((nav) => (nav.current, nav.search.query)));
    if (ensembl.isValidId(query)) {
      // Go directly to the entity details if the query is an Ensembl ID.
      return EnsemblResultPage(query);
    }
    if (current is Search) {
      return EnsemblSearchPage();
    }
    if (current is EntityDetails) {
      return EnsemblResultPage(current.id);
    }
    throw UnimplementedError(
        'Navigation to ${current.runtimeType} is not implemented');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EnsemblNavBar(),
        Expanded(child: _buildContent(context)),
      ],
    );
  }
}
