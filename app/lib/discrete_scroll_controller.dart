import 'dart:async';

import 'package:flutter/material.dart';

class DiscreteScrollController extends ScrollController {
  final double stepSize;

  Timer? _timer;
  bool _jumping = false;
  bool _scrolling = false;

  DiscreteScrollController({
    required this.stepSize,
    super.initialScrollOffset,
    super.keepScrollOffset,
    super.debugLabel,
    super.onAttach,
    super.onDetach,
  }) {
    addListener(_onScroll);
  }

  set scrolling(bool value) {
    _scrolling = value;
    if (value) {
      // Currently scrolling, ensure timer is stopped.
      _stopTimer();
      return;
    }
    // We've stopped scrolling, start the timer.
    _startTimer();
  }

  bool get isScrolling => _scrolling || _timer != null;

  @override
  void dispose() {
    _stopTimer();
    removeListener(_onScroll);
    super.dispose();
  }

  void jumpToNormalized(double value) {
    if (!hasClients) return;
    if (positions.length != 1) return;
    _jumping = true;
    jumpTo(value);
    _jumping = false;
  }

  void jumpToNormalizedRounded(double value) {
    if (!hasClients) return;
    if (positions.length != 1) return;
    _jumping = true;
    jumpToNormalized(_snap(value));
    _jumping = false;
  }

  void _startTimer() {
    _stopTimer();
    _timer = Timer(const Duration(milliseconds: 100), _onTimer);
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _onScroll() {
    if (_jumping || _scrolling) return;
    _startTimer();
  }

  void _onTimer() {
    _stopTimer();
    if (!hasClients) return;
    if (positions.length != 1) return;
    jumpToNormalized(_snap(offset));
  }

  double _snap(double value) => snap(value, stepSize);
}

double snap(double value, double stepSize) => value - (value % stepSize);
