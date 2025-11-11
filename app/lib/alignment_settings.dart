import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:oligotool/alignment.dart';
import 'package:oligotool/alignment_view.dart';

class AlignmentSettingsEditor extends StatefulWidget {
  final AlignmentSettings initialSettings;

  const AlignmentSettingsEditor({
    super.key,
    required this.initialSettings,
  });

  @override
  State<AlignmentSettingsEditor> createState() =>
      _AlignmentSettingsEditorState();
}

class _AlignmentSettingsEditorState extends State<AlignmentSettingsEditor> {
  late TextEditingController _gapOpenController;
  late TextEditingController _gapExtendController;
  late TextEditingController _endOpenController;
  late TextEditingController _endExtendController;
  String? _gapOpenError;
  String? _gapExtendError;
  String? _endOpenError;
  String? _endExtendError;

  bool get _valid =>
      _gapOpenError == null &&
      _gapExtendError == null &&
      _endOpenError == null &&
      _endExtendError == null;

  static const _kInvalidNumberError = 'Invalid number';

  @override
  void initState() {
    super.initState();
    final settings = widget.initialSettings;
    _gapOpenController =
        TextEditingController(text: settings.gapOpen.toString())
          ..addListener(_validateGapOpen);
    _gapExtendController =
        TextEditingController(text: settings.gapExtend.toString())
          ..addListener(_validateGapExtend);
    _endOpenController =
        TextEditingController(text: settings.endOpen.toString())
          ..addListener(_validateEndOpen);
    _endExtendController =
        TextEditingController(text: settings.endExtend.toString())
          ..addListener(_validateEndExtend);
  }

  void _validateGapOpen() {
    try {
      double.parse(_gapOpenController.text);
      if (_gapOpenError != null) {
        setState(() => _gapOpenError = null);
      }
    } catch (e) {
      setState(() => _gapOpenError = _kInvalidNumberError);
    }
  }

  void _validateGapExtend() {
    try {
      double.parse(_gapExtendController.text);
      if (_gapExtendError != null) {
        setState(() => _gapExtendError = null);
      }
    } catch (e) {
      setState(() => _gapExtendError = _kInvalidNumberError);
    }
  }

  void _validateEndOpen() {
    try {
      double.parse(_endOpenController.text);
      if (_endOpenError != null) {
        setState(() => _endOpenError = null);
      }
    } catch (e) {
      setState(() => _endOpenError = _kInvalidNumberError);
    }
  }

  void _validateEndExtend() {
    try {
      double.parse(_endExtendController.text);
      if (_endExtendError != null) {
        setState(() => _endExtendError = null);
      }
    } catch (e) {
      setState(() => _endExtendError = _kInvalidNumberError);
    }
  }

  @override
  void dispose() {
    _gapOpenController
      ..removeListener(_validateGapOpen)
      ..dispose();
    _gapExtendController
      ..removeListener(_validateGapExtend)
      ..dispose();
    _endOpenController
      ..removeListener(_validateEndOpen)
      ..dispose();
    _endExtendController
      ..removeListener(_validateEndExtend)
      ..dispose();
    super.dispose();
  }

  void _onConfirm(BuildContext context) {
    final gapOpen = double.parse(_gapOpenController.text);
    final gapExtend = double.parse(_gapExtendController.text);
    final endOpen = double.parse(_endOpenController.text);
    final endExtend = double.parse(_endExtendController.text);
    Navigator.of(context).pop(AlignmentSettings(
      gapOpen: gapOpen,
      gapExtend: gapExtend,
      endOpen: endOpen,
      endExtend: endExtend,
    ));
  }

  void _onCancel(BuildContext context) {
    Navigator.of(context).pop();
  }

  Widget _buildNumField(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required String? errorText,
    required TextStyle textStyle,
  }) =>
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
          child: SizedBox(
            width: 200,
            height: 70,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Material(
                  color: Theme.of(context).cardColor,
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      labelText: label,
                      errorText: errorText,
                      labelStyle: textStyle.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      border: OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 4.0,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color:
                              Theme.of(context).colorScheme.onSurface.withAlpha(128),
                        ),
                      ),
                    ),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9]|-|\.')),
                    ],
                    keyboardType: TextInputType.number,
                    style: textStyle.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontFamily: kFont,
          fontSize: 14.0,
        );
    final valid = _valid;
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNumField(
              context,
              label: 'Gap Open',
              controller: _gapOpenController,
              errorText: _gapOpenError,
              textStyle: textStyle,
            ),
            SizedBox(width: 8),
            _buildNumField(
              context,
              label: 'Gap Extend',
              controller: _gapExtendController,
              errorText: _gapExtendError,
              textStyle: textStyle,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNumField(
              context,
              label: 'End Open',
              controller: _endOpenController,
              errorText: _endOpenError,
              textStyle: textStyle,
            ),
            SizedBox(width: 8),
            _buildNumField(
              context,
              label: 'End Extend',
              controller: _endExtendController,
              errorText: _endExtendError,
              textStyle: textStyle,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Material(
                  color: Theme.of(context).cardColor,
                  child: InkWell(
                    onTap: valid ? () => _onConfirm(context) : null,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          'Confirm',
                          style: textStyle.copyWith(
                            color: textStyle.color!.withAlpha(
                              valid ? 255 : 100,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Material(
                  color: Theme.of(context).cardColor,
                  child: InkWell(
                    onTap: () => _onCancel(context),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          'Cancel',
                          style: textStyle,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
