import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oligotool/autosave.dart';
import 'package:oligotool/storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_options.g.dart';

class AppOptions {
  final int currentTab;

  AppOptions({required this.currentTab});

  factory AppOptions.initial() {
    return AppOptions(currentTab: 0);
  }

  factory AppOptions.fromJson(Map<String, dynamic> json) {
    return AppOptions(
      currentTab: json['ct'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ct': currentTab,
    };
  }

  AppOptions copyWith({int? currentTab}) {
    return AppOptions(
      currentTab: currentTab ?? this.currentTab,
    );
  }
}

Future<AppOptions> loadAppOptionsBase(FlutterSecureStorage storage) async {
  final dbJson = await storage.read(key: 'prefs');
  if (dbJson?.isEmpty ?? true) return AppOptions.initial();
  return AppOptions.fromJson(Map<String, dynamic>.from(jsonDecode(dbJson!)));
}

Future<AppOptions> loadAppOptions(FlutterSecureStorage storage) =>
    loadAppOptionsBase(storage);

Future<void> saveAppOptions(AppOptions options, FlutterSecureStorage storage) =>
    storage.write(key: 'prefs', value: jsonEncode(options.toJson()));

@Riverpod(keepAlive: true)
class AppOptionsNotifier extends _$AppOptionsNotifier with Autosave {
  final AppOptions? initialState;

  AppOptionsNotifier({this.initialState});

  @override
  AppOptions build() {
    return initialState ?? AppOptions.initial();
  }

  Future<void> load() async {
    state = await loadAppOptions(secureStorage);
  }

  Future<void> save() => saveAppOptions(state, secureStorage);

  Future<void> setCurrentTab(int tab) async {
    state = state.copyWith(currentTab: tab);
    startSaveTimer(save);
  }
}
