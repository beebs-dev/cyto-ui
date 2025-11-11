import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oligotool/api.dart';
import 'package:oligotool/storage.dart';
import 'package:oligotool/user/session.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_credentials.g.dart';

const kUserCredentialsKey = 'user_credentials';

Future<UserCredentials?> loadUserCredentials(FlutterSecureStorage storage) async {
  final dbJson = await storage.read(key: kUserCredentialsKey);
  if (dbJson == null) return null;
  return UserCredentials.fromMap(json.decode(dbJson));
}

Future<void> saveUserCredentials(UserCredentials creds, FlutterSecureStorage storage) async {
  await storage.write(key: kUserCredentialsKey, value: jsonEncode(creds.toMap()));
}

Future<void> deleteUserCredentials(FlutterSecureStorage storage) async {
  await storage.delete(key: kUserCredentialsKey);
}

@Riverpod(keepAlive: true)
class UserCredentialsNotifier extends _$UserCredentialsNotifier {
  final UserCredentials? initialCredentials;

  UserCredentialsNotifier({this.initialCredentials});

  @override
  UserCredentials? build() {
    return initialCredentials;
  }

  bool get isLoggedIn => state != null;

  Future<UserCredentials> refresh() async {
    if (state == null) {
      throw InvalidCredentialsError();
    }
    print('Refreshing access token');
    try {
      final creds = await userRefresh(state!);
      await saveUserCredentials(creds, secureStorage);
      state = creds;
      return creds;
    } catch (err) {
      print('Error refreshing access token: $err');
      state = null;
      rethrow;
    }
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    final creds = await userLogin(username, password);
    state = creds;
    await saveUserCredentials(creds, secureStorage);
  }

  Future<void> logout() async {
    if (state == null) return;
    await signOut(state!);
    state = null;
    await deleteUserCredentials(secureStorage);
    await ref.read(sessionNotifierProvider.notifier).disconnect();
  }
}
