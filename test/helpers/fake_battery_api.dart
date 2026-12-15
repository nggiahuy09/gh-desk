import 'dart:async';

import 'package:flutter/services.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/battery_api.g.dart';

// The canvas's battery, on battery power: 62%, 31 °C.
PlatformBatterySnapshot batterySnapshot({
  PlatformBatteryHealth health = PlatformBatteryHealth.good,
  PlatformBatteryPlug plug = PlatformBatteryPlug.none,
  PlatformBatteryStatus status = PlatformBatteryStatus.discharging,
  double? temperatureCelsius = 31.0,
  int? chargeTimeRemainingMillis,
  int? level = 62,
  bool isPresent = true,
}) => PlatformBatterySnapshot(
  health: health,
  plug: plug,
  status: status,
  temperatureCelsius: temperatureCelsius,
  chargeTimeRemainingMillis: chargeTimeRemainingMillis,
  level: level,
  isPresent: isPresent,
);

// Answers read() with the snapshot or failure the test set, with no platform channel; can hold a read until the test lets it finish.
final class FakeBatteryApi extends BatteryApi {
  FakeBatteryApi([PlatformBatterySnapshot? snapshot]) : _snapshot = snapshot ?? batterySnapshot();

  Completer<void>? _held;
  PlatformException? _failure;
  PlatformBatterySnapshot _snapshot;
  int _readCount = 0;

  int get readCount => _readCount;

  @override
  Future<PlatformBatterySnapshot> read() async {
    _readCount++;
    await _held?.future;
    final failure = _failure;
    if (failure != null) throw failure;
    return _snapshot;
  }

  void answer(PlatformBatterySnapshot snapshot) => _reply(snapshot, null);

  // Every read from now on throws failure, until answer().
  void fail(PlatformException failure) => _reply(_snapshot, failure);

  // Reads from now on wait until release().
  void hold() => _held = Completer<void>();

  void release() {
    _held?.complete();
    _held = null;
  }

  void _reply(PlatformBatterySnapshot snapshot, PlatformException? failure) {
    _snapshot = snapshot;
    _failure = failure;
  }
}
