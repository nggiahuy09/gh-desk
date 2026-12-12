import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';

final class ClockTickerDatasource {
  const ClockTickerDatasource();

  // The local time cut down to whole intervals: once on listen, on every app resume, then at every boundary.
  Stream<DateTime> watch(Duration interval) => _Ticker(interval).stream;
}

// Each tick reads the time again and waits for the next boundary from there,
// so timer drift or a changed system time is fixed by the next tick.
final class _Ticker {
  _Ticker(this._interval) {
    _controller = StreamController<DateTime>(onListen: _start, onPause: _stop, onResume: _tick, onCancel: _cancel);
  }

  final Duration _interval;

  late final StreamController<DateTime> _controller;
  // A timer can fire late after the phone sleeps with the screen off, so coming back to the app ticks at once.
  AppLifecycleListener? _lifecycleListener;
  DateTime? _lastBoundary;
  Timer? _timer;

  Stream<DateTime> get stream => _controller.stream;

  void _start() {
    _lifecycleListener = AppLifecycleListener(onResume: _onAppResume);
    _tick();
  }

  // Every UTC offset in use is a whole number of minutes, so local minute boundaries fall on UTC ones.
  void _tick() {
    final micros = clock.now().microsecondsSinceEpoch;
    final intoInterval = micros % _interval.inMicroseconds;
    final boundary = DateTime.fromMicrosecondsSinceEpoch(micros - intoInterval);
    // A timer firing a moment early lands on the boundary already sent: skip it, the next one is that moment away.
    if (boundary != _lastBoundary) {
      _lastBoundary = boundary;
      _controller.add(boundary);
    }
    _timer = Timer(Duration(microseconds: _interval.inMicroseconds - intoInterval), _tick);
  }

  // A paused listener gets the time when it resumes instead.
  // Sent even inside the boundary already sent, so a listener can act on the resume itself.
  void _onAppResume() {
    if (_controller.isPaused) return;
    _stop();
    _lastBoundary = null;
    _tick();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _cancel() {
    _lifecycleListener?.dispose();
    _lifecycleListener = null;
    _stop();
  }
}
