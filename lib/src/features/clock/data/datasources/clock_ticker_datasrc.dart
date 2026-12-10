import 'dart:async';

import 'package:clock/clock.dart';

final class ClockTickerDatasource {
  const ClockTickerDatasource();

  // The local time cut down to whole intervals: once on listen, then at every boundary.
  Stream<DateTime> watch(Duration interval) => _Ticker(interval).stream;
}

// Each tick reads the time again and waits for the next boundary from there,
// so timer drift, a late wake-up or a changed system time is fixed by the next tick.
final class _Ticker {
  _Ticker(this._interval) {
    _controller = StreamController<DateTime>(onListen: _tick, onPause: _stop, onResume: _tick, onCancel: _stop);
  }

  final Duration _interval;

  late final StreamController<DateTime> _controller;
  Timer? _timer;
  DateTime? _lastBoundary;

  Stream<DateTime> get stream => _controller.stream;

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

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }
}
