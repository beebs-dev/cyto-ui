import 'package:flutter/material.dart';

bool listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

Size textSize(String text, TextStyle style) => (TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: 0, maxWidth: double.infinity))
        .size;

String altKey(ThemeData theme) {
  switch (theme.platform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
    case TargetPlatform.linux:
    case TargetPlatform.fuchsia:
    case TargetPlatform.windows:
      return 'Alt';
    case TargetPlatform.macOS:
      return '⌥';
  }
}

String ctrlKey(ThemeData theme) {
  switch (theme.platform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
    case TargetPlatform.linux:
    case TargetPlatform.fuchsia:
    case TargetPlatform.windows:
      return 'Ctrl';
    case TargetPlatform.macOS:
      return '⌘';
  }
}
