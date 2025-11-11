import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/linking_pcr_state.dart';
import 'package:oligotool/sequence_database.dart';
import 'package:oligotool/user/user_credentials.dart';
import 'package:oligotool/api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

part 'session.g.dart';

const Duration reconnectDelay = Duration(seconds: 3);

class ContextNotMounted extends Error {
  final dynamic originalError;

  ContextNotMounted({this.originalError});
}

class ConnectionTimedOut extends Error {}

enum ConnectionStatus {
  connected,
  disconnected,
  connecting,
  error,
}

class Session {
  bool listening;
  UserCredentials? creds;
  ConnectionStatus status = ConnectionStatus.disconnected;
  WebSocketChannel? channel;
  String? error;

  Session({
    this.creds,
    this.listening = false,
    this.status = ConnectionStatus.disconnected,
    this.channel,
    this.error,
  });

  Future<void> disconnect() async {
    await channel?.sink.close();
  }

  void connectWebSock(UserCredentials creds) {
    print('Connecting websock channel as user \'${creds.username}\'');
    creds = creds;
    status = ConnectionStatus.connecting;
    channel = doConnectWebSock(creds);
  }
}

class SessionManager {
  static Session? _instance;

  static Session get session {
    var existing = _instance;
    if (existing != null) return existing;
    final inst = Session();
    _instance = inst;
    return inst;
  }
}

@Riverpod(
  keepAlive: true,
  dependencies: [
    SequenceDatabaseNotifier,
    LayoutNotifier,
    ViewOligosNotifier,
  ],
)
class SessionNotifier extends _$SessionNotifier {
  WidgetRef? widgetRef;

  SessionNotifier() {
    print('SessionNotifier created');
  }

  @override
  Session build() {
    return SessionManager.session;
  }

  void sendPong() {
    SessionManager.session.channel!.sink.add(jsonEncode({'type': 'pong'}));
  }

  void handleWebSockMessage(dynamic message) {
    final obj = jsonDecode(message) as Map<String, dynamic>;
    print('websock message: $obj');
    switch (obj['type']) {
      case 'ping':
        if (!working) {
          working = true;
          print('WebSocket is now connected');
        }
        sendPong();
        break;
      case 'del':
        print('received delete sequence ${obj['payload']}');
        final db = ref.read(sequenceDatabaseNotifierProvider.notifier);
        (json.decode(obj['payload']) as List<dynamic>)
            .map((id) => id as String)
            .forEach(db.removeSequenceLocal);
        break;
      case 'seqs':
        final body =
            json.decode(obj['payload'] as String) as Map<String, dynamic>;
        final d =
            (body['d'] as List<dynamic>?)?.map((id) => id as String).toList() ??
                [];
        final seqs = (body['s'] as List<dynamic>?)
                ?.map((d) => Sequence.fromJson(d as Map<String, dynamic>))
                .toList() ??
            [];
        print('Received ${seqs.length} sequences and ${d.length} deletions');
        // For some reason, this alone isn't triggering a state update.
        final ref = widgetRef;
        if (ref == null || !ref.context.mounted) {
          throw ContextNotMounted();
        }
        final db = ref.read(sequenceDatabaseNotifierProvider.notifier);
        if (seqs.isNotEmpty) db.addSequencesLocal(seqs);
        if (d.isNotEmpty) db.removeSequencesLocal(d);
        break;
      default:
        break;
    }
  }

  bool working = false;

  Future<void> waitForWorking() async {
    bool timedOut = false;
    final timeout =
        Future.delayed(const Duration(seconds: 5)).then((_) => timedOut = true);
    while (!timedOut && !working) {
      await Future.any([
        timeout,
        Future.delayed(const Duration(milliseconds: 100)),
      ]);
    }
    if (!working) {
      throw ConnectionTimedOut();
    }
  }

  Future<void> handle401(dynamic err) async {
    print('WebSocket error 401, attempting to refresh token');

    final BuildContext? context = _context;
    if (context == null ||
        context.mounted == false ||
        widgetRef?.context.mounted == false) {
      print('Warning: context is not mounted, cannot reconnect');
      return;
    }
    final ref = widgetRef!;

    // Maybe we need to refresh the token?
    UserCredentials? creds = widgetRef!.read(userCredentialsNotifierProvider);

    if (creds == null) {
      // Creds are somehow null, so retrying won't fix anything.
      // Attempt to go to the login page and we will attempt reconnect after login.
      // This context is now unrecoverable.
      await disconnect();
      if (context.mounted == false) {
        // This shouldn't happen, but if it does, it's catastrophic.
        throw ContextNotMounted();
      }
      await Navigator.of(context).pushNamed('/user/login');
      return;
    }

    // Disconnect the current WebSocket channel before attempting
    // to refresh the access token. There's no way to continue
    // using this channel.
    await disconnect();

    try {
      // Attempt to refresh the access token.
      creds =
          await ref.read(userCredentialsNotifierProvider.notifier).refresh();
      // Refresh was successful, so we can update the state.
      (SessionManager.session)
        ..creds = creds
        ..status = ConnectionStatus.connecting;
      this.ref.invalidateSelf();
    } catch (e) {
      print('Failed to refresh access token: $e');
      // Refresh failed.
      if (!context.mounted) {
        // We can't even display a proper error message if the context is not mounted.
        throw ContextNotMounted(originalError: e);
      }
      // Default to showing the login page.
      await Navigator.of(context).pushNamed('/user/login');
    }

    if (!context.mounted) {
      // This also shouldn't happen, but if it does, we can't do anything.
      throw ContextNotMounted();
    }

    // Attempt to reconnect to the WebSocket with the new (possibly new) credentials.
    //await ensureConnect();
  }

  Future<void> _ensureListening() async {
    if (SessionManager.session.listening) return;
    print('Ensuring listening on websock');
    working = false;
    final channel = SessionManager.session.channel;
    if (channel == null) {
      throw Exception('Session state channel is null');
    }
    try {
      channel.stream.listen(
        (message) {
          try {
            handleWebSockMessage(message);
          } catch (err) {
            print('Error handling WebSocket message: $err');
          }
        },
        cancelOnError: true,
        onError: (err) async {
          // This is a detached future, so it could be causing this problem.
          // However, the entire function body is wrapped in a try/catch,
          // so it should not throw an uncaught error.
          // Note: when this is called with a non-401 error, it does nothing.
          try {
            print('websock.onError(): $err');
            if (err.toString().contains('401')) {
              // This is the only function call that could be throwing an uncaught error.
              await handle401(err);
            }
            print('end of onError()');
          } catch (err) {
            print('Exception thrown while handling WebSocket error: $err');
          }
        },
        onDone: () async {
          // This is another detached future that could be causing the problem.
          print('websock.onDone()');
          await Future.delayed(reconnectDelay);
          try {
            // This is the only questionable function call where another detached future
            // could be throwing an uncaught error.
            await ensureConnect();
          } catch (err) {
            print('Exception thrown during onDone reconnect attempt: $err');
          }
          print('end of onDone()');
        },
      );
    } catch (err) {
      throw Exception('failed to listen on stream: $err');
    }
    try {
      print('Waiting for channel ready...');
      await channel.ready;
    } catch (err) {
      print('Error waiting for channel ready: $err');
      // We may get "was not upgraded to socket" here in case of 401,
      // in which case, we need to try refreshing the token and reconnecting.
      // If token refresh fails, we need to push the login page.
      // There's no way to detect the 401 specifically, so do this for all errors.
      try {
        if (widgetRef?.context.mounted != true) {
          throw ContextNotMounted();
        }
        await widgetRef!
            .read(userCredentialsNotifierProvider.notifier)
            .refresh();
      } catch (e) {
        final context = _context;
        if (context == null || context.mounted == false) {
          print('Warning: context is not mounted, cannot attempt re-login');
          return;
        }
        // The login page will induce retry upon successful login.
        await Navigator.of(context).pushNamed('/user/login');
        return;
      }
      // Retry connection after a short delay.
      await Future.delayed(reconnectDelay);
      await disconnect();
      await ensureConnect();
      return;
    }
    print('Waiting for initial ping...');
    try {
      await waitForWorking();
    } catch (err) {
      print('Error while waiting for initial ping: $err');
      rethrow;
    }
    print('Initial ping received.');
    SessionManager.session.listening = true;
    //if (_context?.mounted == true) {
    //ref.invalidateSelf();
    //}
  }

  BuildContext? _context;

  set context(BuildContext? context) {
    if (context != null && context.mounted) {
      _context = context;
    } else {
      throw ContextNotMounted();
    }
  }

  // pseudo-mutex
  bool _connecting = false;

  Future<void> disconnect() async {
    _connecting = false;
    await SessionManager.session.disconnect();
    SessionManager.session
      ..status = ConnectionStatus.disconnected
      ..listening = false
      ..channel = null
      ..error = null;
    ref.invalidateSelf();
  }

  Future<void> ensureConnect({BuildContext? newContext}) async {
    // TODO: figure out which detached future is throwing an uncaught error.
    if (_connecting) {
      print('Already connecting, skipping ensureConnect');
      return;
    }
    _connecting = true;
    final attempt = ref.keepAlive();
    try {
      if (newContext != null) {
        // Use the new context
        _context = newContext;
      }
      print('Attempting to connect to WebSocket');
      final ref = widgetRef;
      if (ref == null || ref.context.mounted == false) {
        throw ContextNotMounted();
      }
      final creds = ref.read(userCredentialsNotifierProvider);
      if (creds == null) {
        throw InvalidCredentialsError();
      }
      //final keepAlive = ref.keepAlive();
      try {
        print('Connecting to websock');
        SessionManager.session
          ..status = ConnectionStatus.connecting
          ..listening = false
          ..channel?.sink.close()
          ..connectWebSock(creds);
        await _ensureListening();
        this.ref.invalidateSelf();
        print('Sending initial ping');
        sendPong();
      } catch (err) {
        //keepAlive.close();
        SessionManager.session
          ..status = ConnectionStatus.error
          ..error = err.toString();
        this.ref.invalidateSelf();
        if (err is ConnectionTimedOut) {
          print('Connection timed out, retrying...');
        } else {
          print('Error connecting to WebSocket: $err');
        }
        await disconnect();
        await Future.delayed(reconnectDelay);
        return await ensureConnect();
      }
    } catch (err) {
      print('propogating error in ensureConnect: $err');
      rethrow;
    } finally {
      _connecting = false;
      attempt.close();
    }
  }
}

WebSocketChannel doConnectWebSock(UserCredentials creds) {
  // FIXME: it's really bad to put the access token in the query.
  // However, I don't know of a way to pass it in the headers
  // when on the web platform, since we need to WebSocketChannel
  // and not IOWebSocketChannel.
  final uriBase = 'wss://$apiHost/ws';
  final uri = '$uriBase?at=${creds.base64AccessToken}';
  print('Connecting to $uriBase as \'${creds.username}\'');
  final ch = WebSocketChannel.connect(Uri.parse(uri));
  return ch;

  // NOTE: not supported on web platform
  //return IOWebSocketChannel.connect(
  //  Uri.parse(uri),
  //  pingInterval: const Duration(seconds: 10),
  //  headers: {'AccessToken': creds.accessToken},
  //);
}
