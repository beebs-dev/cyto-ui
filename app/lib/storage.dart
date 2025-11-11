import 'package:flutter_secure_storage/flutter_secure_storage.dart';

FlutterSecureStorage? _secureStorage;

FlutterSecureStorage get secureStorage {
  _secureStorage ??= FlutterSecureStorage();
  return _secureStorage!;
}
