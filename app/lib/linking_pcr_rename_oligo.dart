import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RenameOligoDialog extends ConsumerStatefulWidget {
  final String path;

  const RenameOligoDialog({super.key, required this.path});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _RenameOligoDialogState();
}

class _RenameOligoDialogState extends ConsumerState<RenameOligoDialog> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.path);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildButton(
    BuildContext context, {
    required Widget child,
    required void Function() onTap,
  }) =>
      Material(
        color: Theme.of(context).cardColor,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 16,
            ),
            child: child,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter new oligo name',
              ),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildButton(context,
                    child: Text('Confirm'),
                    onTap: () => Navigator.of(context).pop(_controller.text)),
                _buildButton(context,
                    child: Text('Cancel'),
                    onTap: () => Navigator.of(context).pop()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
