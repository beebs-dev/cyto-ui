import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/sequence_database.dart';
import 'package:oligotool/user/session.dart';
import 'package:oligotool/user/user_credentials.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  bool _phase = true;
  final String _message = 'Loading app...';
  Timer? _timer;

  final delay = const Duration(milliseconds: 1200);

  @override
  void initState() {
    super.initState();
    setTimer();
    WidgetsBinding.instance
        .addPostFrameCallback((timeStamp) async => await ensure());
  }

  Future<void> ensure() async {
    if (ref.read(userCredentialsNotifierProvider.notifier).isLoggedIn) {
      try {
        await ref
            .read(sequenceDatabaseNotifierProvider.notifier)
            .load(context: context);
      } catch (err) {
        print('splash failed to load sequence db: $err');
      }
      if (!mounted) return;
      try {
        await ref
            .read(sessionNotifierProvider.notifier)
            .ensureConnect(newContext: context);
      } catch (err) {
        print('splash failed to connect websock: $err');
      }
    } else {
      if (!mounted) return;
      await Navigator.of(context).pushNamed('/user/login');
      if (!mounted) return;
      try {
        await ref
            .read(sequenceDatabaseNotifierProvider.notifier)
            .load(context: context);
      } catch (err) {
        print('splash failed to load sequence db: $err');
      }
    }
    if (!mounted) return;
    Navigator.of(context).popAndPushNamed('/home');
  }

  @override
  void dispose() {
    super.dispose();
    _timer?.cancel();
  }

  void setTimer() {
    _timer?.cancel();
    _timer = Timer(delay, () {
      if (!mounted) return;
      setState(() => _phase = !_phase);
      setTimer();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedOpacity(
                duration: delay,
                opacity: _phase ? 0.37 : 0.1,
                child: Container(
                  constraints: const BoxConstraints(
                    maxWidth: 300,
                  ),
                  child: const AspectRatio(
                    aspectRatio: 1,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  _message,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
