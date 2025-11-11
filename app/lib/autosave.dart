import 'dart:async';

mixin Autosave {
  Timer? _saveTimer;

  void _onSaveTimer(Future<void> Function() onSave) async {
    stopSaveTimer();
    try {
      await onSave();
      print('Editor state saved successfully.');
    } catch (e) {
      print('Error saving editor state: $e');
    }
  }

  void stopSaveTimer() {
    _saveTimer?.cancel();
    _saveTimer = null;
  }

  void startSaveTimer(Future<void> Function() onSave) {
    stopSaveTimer();
    _saveTimer = Timer(const Duration(seconds: 1), () => _onSaveTimer(onSave));
  }
}
