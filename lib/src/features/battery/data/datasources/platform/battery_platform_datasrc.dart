import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../../../base/gateway/platform/pigeon/battery_api.g.dart';

final class BatteryPlatformDatasource {
  const BatteryPlatformDatasource(this._api);

  final BatteryApi _api;

  // Reads at once, then again nextReadIn after each read (given null after a failed one); a failure or a read over 5 s arrives as a stream error.
  // Stops while the app is hidden or the listener pauses, and reads at once when either comes back.
  Stream<PlatformBatterySnapshot> watch(Duration Function(PlatformBatterySnapshot? snapshot) nextReadIn) => _Poller(_api, nextReadIn).stream;
}

final class _Poller {
  _Poller(this._api, this._nextReadIn) {
    _controller = StreamController<PlatformBatterySnapshot>(onListen: _start, onPause: _stop, onResume: _readIfShown, onCancel: _cancel);
  }

  final BatteryApi _api;
  final Duration Function(PlatformBatterySnapshot? snapshot) _nextReadIn;

  // A platform call can hang (a blocked main thread, a lost reply); polling then goes on after a stream error.
  static const _readTimeout = Duration(seconds: 5);

  late final StreamController<PlatformBatterySnapshot> _controller;
  AppLifecycleListener? _lifecycleListener;
  // Bumped by every read and every stop, so a read still under way when a newer one starts or polling stops is dropped.
  int _generation = 0;
  Timer? _timer;

  Stream<PlatformBatterySnapshot> get stream => _controller.stream;

  // Visible, focused or not (split screen, notification shade); null before the first lifecycle report.
  bool get _isAppShown => switch (WidgetsBinding.instance.lifecycleState) {
    null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
    AppLifecycleState.hidden || AppLifecycleState.paused || AppLifecycleState.detached => false,
  };

  // Listened to while the app is hidden, the first read waits for the app to show.
  void _start() {
    _lifecycleListener = AppLifecycleListener(onHide: _stop, onShow: _onAppShown);
    _readIfShown();
  }

  void _read() {
    _stop();
    unawaited(_readThenSchedule(_generation));
  }

  Future<void> _readThenSchedule(int generation) async {
    PlatformBatterySnapshot? snapshot;
    try {
      snapshot = await _api.read().timeout(_readTimeout);
    } on Object catch (error, stackTrace) {
      if (generation == _generation) _controller.addError(error, stackTrace);
    }
    if (generation != _generation) return;
    if (snapshot != null) _controller.add(snapshot);
    _timer = Timer(_nextReadIn.call(snapshot), _read);
  }

  void _readIfShown() {
    if (_isAppShown) _read();
  }

  // A paused listener reads when it resumes instead.
  void _onAppShown() {
    if (!_controller.isPaused) _read();
  }

  void _stop() {
    _generation++;
    _timer?.cancel();
    _timer = null;
  }

  void _cancel() {
    _lifecycleListener?.dispose();
    _lifecycleListener = null;
    _stop();
  }
}
