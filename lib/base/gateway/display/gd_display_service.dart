import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

// Keeps the deck in landscape, full screen and awake while the app is in the foreground.
final class GDDisplayService {
  GDDisplayService([Future<void> Function()? keepScreenOn]) : _keepScreenOn = keepScreenOn ?? WakelockPlus.enable;

  final Future<void> Function() _keepScreenOn;

  static final _log = Logger('Display');
  static const List<DeviceOrientation> _orientations = [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight];

  AppLifecycleListener? _lifecycleListener;

  // The OS can release the wakelock or bring the system bars back while the app is away, so every resume re-applies them.
  Future<void> start() async {
    _lifecycleListener ??= AppLifecycleListener(onResume: _onResume);
    await _apply();
    _log.info('Display service started');
  }

  void dispose() {
    _lifecycleListener?.dispose();
    _lifecycleListener = null;
  }

  void _onResume() => unawaited(_apply());

  Future<void> _apply() async {
    await _run('lock landscape', () => SystemChrome.setPreferredOrientations(_orientations));
    await _run('hide system bars', () => SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
    await _run('keep screen on', _keepScreenOn);
  }

  // A failing step must not skip the others or stop the app from starting.
  Future<void> _run(String step, Future<void> Function() action) async {
    try {
      await action.call();
    } on Exception catch (error, stackTrace) {
      _log.severe('Could not $step', error, stackTrace);
    }
  }
}
