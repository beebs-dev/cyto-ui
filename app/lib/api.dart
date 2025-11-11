import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hash/hash.dart';
import 'package:http/http.dart' as http;
import 'package:oligotool/sequence_database.dart';
import 'package:oligotool/storage.dart';
import 'package:oligotool/user/user_credentials.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:convert/convert.dart';

const int minUsernameLength = 4;
const int minPasswordLength = 8;

class InvalidCredentialsError extends Error {}

class ApiStatusError extends Error {
  final int statusCode;
  final String message;

  ApiStatusError(this.statusCode, this.message);

  @override
  String toString() {
    return 'ApiStatusError(statusCode: $statusCode, message: $message)';
  }
}

class UserCredentials {
  final String id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String accessToken;
  final bool enabled;

  UserCredentials({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.accessToken,
    required this.enabled,
  });

  String get base64AccessToken => base64UrlEncode(utf8.encode(accessToken));

  static UserCredentials fromMap(Map<dynamic, dynamic> m) => UserCredentials(
        id: m['id'],
        username: m['username'],
        email: m['email'],
        firstName: m['firstName'],
        lastName: m['lastName'],
        accessToken: m['accessToken'],
        enabled: m['enabled'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'username': username,
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'accessToken': accessToken,
        'enabled': enabled,
      };
}

enum SequenceType {
  dna,
  rna,
  protein;

  Color get color {
    switch (this) {
      case SequenceType.dna:
        return const Color(0xFF2196F3); // Blue
      case SequenceType.rna:
        return const Color(0xFFF44336); // Red
      case SequenceType.protein:
        return const Color(0xFF4CAF50); // Green
    }
  }

  int toInt() {
    switch (this) {
      case SequenceType.dna:
        return 0;
      case SequenceType.rna:
        return 1;
      case SequenceType.protein:
        return 2;
    }
  }

  static SequenceType fromInt(int value) {
    switch (value) {
      case 0:
        return SequenceType.dna;
      case 1:
        return SequenceType.rna;
      case 2:
        return SequenceType.protein;
      default:
        throw ArgumentError('Invalid SequenceType value: $value');
    }
  }

  @override
  String toString() {
    switch (this) {
      case SequenceType.dna:
        return 'DNA';
      case SequenceType.rna:
        return 'RNA';
      case SequenceType.protein:
        return 'Protein';
    }
  }
}

class Sequence {
  final String id;
  String? creatorId;
  final SequenceType type;
  final String data;
  final DateTime timestamp;
  final String? description;

  Sequence({
    required this.id,
    this.creatorId,
    this.type = SequenceType.dna,
    required this.data,
    required this.timestamp,
    this.description,
  });

  String? _hash;

  String get hash {
    final cached = _hash;
    if (cached != null) return cached;
    final md5 = MD5();
    md5.update(id.codeUnits);
    if (creatorId != null) {
      md5.update(creatorId!.codeUnits);
    }
    md5.update([type.toInt()]);
    md5.update(data.codeUnits);
    md5.update(timestamp.toIso8601String().codeUnits);
    if (description != null) {
      md5.update(description!.codeUnits);
    }
    final value = hex.encode(md5.digest());
    _hash = value;
    return value;
  }

  Sequence get complement => Sequence(
        creatorId: creatorId,
        id: id,
        type: type,
        data: data.toUpperCase().split('').map((char) {
          switch (char) {
            case 'A':
              return 'T';
            case 'T':
              return 'A';
            case 'C':
              return 'G';
            case 'G':
              return 'C';
            case 'U':
              return 'A'; // RNA complement
            default:
              return char; // Non-nucleotide characters remain unchanged
          }
        }).join(),
        timestamp: timestamp,
      );

  Sequence get reversed => Sequence(
        creatorId: creatorId,
        id: id,
        type: type,
        data: data.split('').reversed.join(),
        timestamp: timestamp,
        description: description,
      );

  String get fasta {
    var result = '>$id';
    if (description != null) {
      result += ' $description';
    }
    result += '\n$data';
    return result;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    final Sequence otherSeq = other as Sequence;
    return hash == otherSeq.hash;
  }

  @override
  String toString() {
    return 'Sequence{id: $id, description: $description, type: $type, sequence: $data}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        if (creatorId != null) 'creatorID': creatorId,
        'type': type.toInt(),
        'data': data,
        'timestamp': timestamp.toIso8601String(),
        if (description != null) 'description': description,
      };

  factory Sequence.fromJson(Map<String, dynamic> json) => Sequence(
        creatorId: json['creatorID'] as String,
        id: json['id'] as String,
        type: SequenceType.fromInt(json['type'] as int),
        data: json['data'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        description: json['description'] as String?,
      );

  @override
  int get hashCode => hash.hashCode;
}

const apiHost = 'aa-api.beebs.dev';

Future<UserCredentials> createAccount({
  required String username,
  required String email,
  required String firstName,
  required String lastName,
  required String password,
}) async {
  final url = Uri.https(apiHost, 'user/register');
  final response = await http.post(url,
      body: json.encode({
        'username': username,
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'password': password,
      }));
  if (response.statusCode != 200) {
    throw ApiStatusError(response.statusCode, response.body);
  }
  final decodedResponse = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
  return UserCredentials(
    id: decodedResponse['id'],
    username: username,
    email: email,
    firstName: firstName,
    lastName: lastName,
    accessToken: decodedResponse['accessToken'],
    enabled: decodedResponse['enabled'],
  );
}

Future<void> clearStorage() async {
  final storage = secureStorage;
  await storage.delete(key: kUserCredentialsKey);
  await storage.delete(key: 'inputA');
  await storage.delete(key: 'inputB');
  await storage.delete(key: 'db');
}

Future<void> signOut(UserCredentials creds) async {
  await clearStorage();
  final url = Uri.https(apiHost, 'user/signout');
  final response = await http.post(url, headers: {
    'AccessToken': creds.accessToken,
  });
  if (response.statusCode == 401) {
    // There's nothing that can be done, so assume the user is already logged out.
    return;
  } else if (response.statusCode != 200) {
    throw ApiStatusError(response.statusCode, response.body);
  }
}

Future<UserCredentials> userLogin(
  String username,
  String password,
) async {
  final url = Uri.https(apiHost, 'user/login');
  final response = await http.post(url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'username': username,
        'password': password,
      }));
  if (response.statusCode == 401) {
    throw InvalidCredentialsError();
  } else if (response.statusCode != 200) {
    throw ApiStatusError(response.statusCode, response.body);
  }
  final decodedResponse = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
  return UserCredentials.fromMap(decodedResponse);
}

Future<UserCredentials> userRefresh(UserCredentials creds) async {
  final response = await http.get(
    Uri.https(apiHost, 'user/refresh'),
    headers: {'AccessToken': creds.accessToken},
  );
  if (response.statusCode != 200) {
    throw ApiStatusError(response.statusCode, response.body);
  }
  return UserCredentials.fromMap(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map);
}

Future<bool> userExists(String username) async {
  final url = Uri.https(apiHost, 'user/exists', {
    'u': username,
  });
  final response = await http.get(url);
  if (response.statusCode != 200) {
    throw ApiStatusError(response.statusCode, response.body);
  }
  final decodedResponse = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
  return decodedResponse['exists'] as bool;
}

Future<bool> emailExists(String email) async {
  final url = Uri.https(apiHost, 'user/exists', {
    'e': email,
  });
  final response = await http.get(url);
  if (response.statusCode != 200) {
    throw ApiStatusError(response.statusCode, response.body);
  }
  final decodedResponse = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
  return decodedResponse['exists'] as bool;
}

Future<bool> projectExists(String name) async {
  final url = Uri.https(apiHost, 'project/exists', {
    'n': name,
  });
  final response = await http.get(url);
  if (response.statusCode != 200) {
    throw ApiStatusError(response.statusCode, response.body);
  }
  final decodedResponse = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
  return decodedResponse['exists'] as bool;
}

Future<void> createSequences({
  required UserCredentials creds,
  required List<Sequence> seqs,
  List<String>? deleteIds,
}) async {
  final response = await http.put(
    Uri.https(apiHost, 'vault/create'),
    headers: {
      'Content-Type': 'application/json',
      'AccessToken': creds.accessToken,
    },
    body: json.encode({
      if (deleteIds?.isNotEmpty == true) 'd': deleteIds,
      's': seqs
          .map((s) => {
                'id': s.id,
                'type': s.type.toInt(),
                'data': s.data,
                'description': s.description,
              })
          .toList(),
    }),
  );
  if (response.statusCode == 401) {
    throw InvalidCredentialsError();
  }
  if (response.statusCode != 200) {
    throw ApiStatusError(response.statusCode, response.body);
  }
}

Future<void> deleteSequence({
  required UserCredentials creds,
  required String id,
}) =>
    deleteSequences(creds: creds, ids: [id]);

Future<void> deleteSequences({
  required UserCredentials creds,
  required List<String> ids,
}) async {
  final response = await http.delete(
    Uri.https(apiHost, 'vault/delete'),
    headers: {
      'Content-Type': 'application/json',
      'AccessToken': creds.accessToken,
    },
    body: json.encode({'ids': ids}),
  );
  if (response.statusCode == 401) {
    throw InvalidCredentialsError();
  }
  if (response.statusCode != 200) {
    throw ApiStatusError(response.statusCode, response.body);
  }
}

Future<SequenceDb> listSequencesBase(UserCredentials creds) async {
  final response = await http.get(
    Uri.https(apiHost, 'vault/list'),
    headers: {
      'Content-Type': 'application/json',
      'AccessToken': creds.accessToken,
    },
  );
  if (response.statusCode == 401) {
    throw InvalidCredentialsError();
  }
  if (response.statusCode != 200) {
    throw ApiStatusError(response.statusCode, response.body);
  }
  return SequenceDb.fromJson(
    jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
  ).unflatten();
}

Future<T> wrapRetry<T>({
  required Ref ref,
  BuildContext? context,
  required Future<T> Function(UserCredentials) f,
  bool retry = false,
}) async {
  final creds = ref.read(userCredentialsNotifierProvider);
  try {
    if (creds == null) throw InvalidCredentialsError();
    return await f(creds);
  } catch (err) {
    print('API request failed with error: $err');
    if (err is ApiStatusError) {
      if (err.statusCode == 504 && retry) {
        if (context?.mounted == false) {
          // The context is no longer valid, so we cannot retry.
          rethrow;
        }
        return await wrapRetry(
          ref: ref,
          context: context,
          f: f,
          retry: false,
        );
      }
    }
    if (err is! InvalidCredentialsError) rethrow;
    try {
      await ref.read(userCredentialsNotifierProvider.notifier).refresh();
    } catch (e) {
      if (context?.mounted == false) {
        // Token refresh failed and the context is no longer valid.
        // We're not able to display the login page. State is unrecoverable.
        rethrow;
      }
      await Navigator.of(context!).pushNamed('/user/login');
    }
    if (!ref.mounted) {
      throw ErrorSummary('API call failed and the app is no longer mounted.');
    }
    final creds = ref.read(userCredentialsNotifierProvider);
    if (creds == null) throw InvalidCredentialsError();
    return await f(creds);
  }
}
