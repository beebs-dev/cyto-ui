import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SequenceSelector extends ConsumerStatefulWidget {
  final double? width;

  const SequenceSelector({super.key, this.width});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SequenceSelectorState();
}

class _SequenceSelectorState extends ConsumerState<SequenceSelector> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
            'TODO: show a more sophisticated search UI'),
      ),
    );
  }
}
