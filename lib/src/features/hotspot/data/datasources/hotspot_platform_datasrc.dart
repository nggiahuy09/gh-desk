import 'package:flutter/services.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/gateway/platform/gd_poller.dart';
import '../../../../../base/gateway/platform/pigeon/hotspot_api.g.dart';

final class HotspotPlatformDatasource {
  const HotspotPlatformDatasource(this._api);

  final HotspotApi _api;

  // Longer than HotspotApiImpl.kt needs for all its own timeouts, so this only ends a switch whose reply was lost.
  static const _switchTimeout = Duration(seconds: 40);

  // The codes HotspotApiImpl.kt throws; see pigeons/hotspot_api.dart.
  static GDException? _exceptionOf(PlatformException error, StackTrace stackTrace) => switch (error.code) {
    'accessDenied' => GDHotspotAccessException(error, stackTrace),
    'phoneLocked' => GDHotspotPhoneLockedException(error, stackTrace),
    'switchLocked' => GDHotspotSwitchLockedException(error, stackTrace),
    'unavailable' => GDHotspotUnavailableException(error, stackTrace),
    'busy' || 'notChanged' || 'pageTimeout' || 'serviceNotRunning' || 'stateUnknown' => GDHotspotNotChangedException(error, stackTrace),
    _ => null,
  };

  // Read while the app shows; see GDPoller.
  Stream<bool> watchEnabled(Duration interval) => GDPoller(_api.isEnabled, (_) => interval).stream;

  Future<void> setEnabled({required bool isEnabled}) async {
    try {
      await (isEnabled ? _api.turnOn() : _api.turnOff()).timeout(_switchTimeout);
    } on PlatformException catch (error, stackTrace) {
      final exception = _exceptionOf(error, stackTrace);
      if (exception == null) rethrow;
      throw exception;
    }
  }
}
