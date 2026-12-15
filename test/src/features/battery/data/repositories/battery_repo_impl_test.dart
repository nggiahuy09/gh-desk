import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/battery_api.g.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/battery/data/datasources/platform/battery_platform_datasrc.dart';
import 'package:gh_deck/src/features/battery/data/repositories/battery_repo_impl.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_charge_state_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_health_enum.dart';

import '../../../../../helpers/fake_battery_api.dart';

final _start = DateTime(2026, 12, 8, 9, 41, 10);
final PlatformBatterySnapshot _charging = batterySnapshot(plug: PlatformBatteryPlug.ac, status: PlatformBatteryStatus.charging);

void main() {
  // The poller listens for app resumes, which needs a binding.
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(getIt.reset);

  test('maps every field of a reading', () {
    _runRepository(batterySnapshot(health: PlatformBatteryHealth.overheat, temperatureCelsius: 41.5, level: 42), (_, _, results) {
      expect(results, [
        const Right<GDException, BatteryEntity>(
          BatteryEntity(chargeState: BatteryChargeState.discharging, health: BatteryHealth.overheat, fullAt: null, temperatureCelsius: 41.5, level: 42, isPresent: true),
        ),
      ]);
    });
  });

  test('keeps what the battery does not report as null, and a missing battery as not present', () {
    _runRepository(batterySnapshot(temperatureCelsius: null, level: null, isPresent: false), (_, _, results) {
      final battery = results.single.getOrElse((_) => throw StateError('no battery'));
      expect(battery.temperatureCelsius, isNull);
      expect(battery.level, isNull);
      expect(battery.isPresent, isFalse);
    });
  });

  group('charge state', () {
    for (final (plug, status, expected) in [
      (PlatformBatteryPlug.ac, PlatformBatteryStatus.charging, BatteryChargeState.charging),
      (PlatformBatteryPlug.other, PlatformBatteryStatus.full, BatteryChargeState.full),
      (PlatformBatteryPlug.usb, PlatformBatteryStatus.notCharging, BatteryChargeState.notCharging),
      (PlatformBatteryPlug.wireless, PlatformBatteryStatus.discharging, BatteryChargeState.discharging),
      (PlatformBatteryPlug.dock, PlatformBatteryStatus.unknown, BatteryChargeState.unknown),
      // Unplugged, only draining: a full or charging status left over from the charger does not count.
      (PlatformBatteryPlug.none, PlatformBatteryStatus.full, BatteryChargeState.discharging),
      (PlatformBatteryPlug.none, PlatformBatteryStatus.charging, BatteryChargeState.discharging),
      // No plug reported: the status alone.
      (PlatformBatteryPlug.unknown, PlatformBatteryStatus.charging, BatteryChargeState.charging),
      (PlatformBatteryPlug.unknown, PlatformBatteryStatus.discharging, BatteryChargeState.discharging),
    ]) {
      test('$plug and $status read as $expected', () {
        _runRepository(batterySnapshot(plug: plug, status: status), (_, _, results) => expect(_battery(results).chargeState, expected));
      });
    }
  });

  test('maps every health condition', () {
    for (final (health, expected) in [
      (PlatformBatteryHealth.good, BatteryHealth.good),
      (PlatformBatteryHealth.overheat, BatteryHealth.overheat),
      (PlatformBatteryHealth.cold, BatteryHealth.cold),
      (PlatformBatteryHealth.dead, BatteryHealth.dead),
      (PlatformBatteryHealth.overVoltage, BatteryHealth.overVoltage),
      (PlatformBatteryHealth.failure, BatteryHealth.failure),
      (PlatformBatteryHealth.unknown, BatteryHealth.unknown),
    ]) {
      _runRepository(batterySnapshot(health: health), (_, _, results) => expect(_battery(results).health, expected));
    }
  });

  group('sharing', () {
    test('every watcher shares one read, and a later one gets the latest reading at once', () {
      fakeAsync((async) {
        final api = FakeBatteryApi();
        getIt.registerSingleton(BatteryPlatformDatasource(api));
        final repository = BatteryRepositoryImpl();
        final first = <Either<GDException, BatteryEntity>>[];
        final second = <Either<GDException, BatteryEntity>>[];
        final firstSubscription = repository.watchBattery().listen(first.add);
        async.flushMicrotasks();

        final secondSubscription = repository.watchBattery().listen(second.add);
        async.flushMicrotasks();
        expect(second, first);
        expect(api.readCount, 1);

        api.answer(batterySnapshot(level: 61));
        async.elapse(const Duration(seconds: 15));
        expect(api.readCount, 2);
        expect(_battery(first).level, 61);
        expect(_battery(second).level, 61);

        unawaited(firstSubscription.cancel());
        unawaited(secondSubscription.cancel());
        async.flushMicrotasks();
        expect(async.pendingTimers, isEmpty);
        unawaited(getIt.reset());
        async.flushMicrotasks();
      }, initialTime: _start);
    });

    test('once every watcher is gone, the next one starts reading afresh', () {
      fakeAsync((async) {
        final api = FakeBatteryApi();
        getIt.registerSingleton(BatteryPlatformDatasource(api));
        final repository = BatteryRepositoryImpl();
        unawaited(repository.watchBattery().listen((_) {}).cancel());
        async.flushMicrotasks();

        final results = <Either<GDException, BatteryEntity>>[];
        final subscription = repository.watchBattery().listen(results.add);
        async.flushMicrotasks();
        expect(api.readCount, 2);
        expect(results, hasLength(1));

        unawaited(subscription.cancel());
        async.flushMicrotasks();
        unawaited(getIt.reset());
        async.flushMicrotasks();
      }, initialTime: _start);
    });
  });

  group('pacing', () {
    test('reads every 15 seconds while not charging', () {
      _runRepository(batterySnapshot(), (async, api, _) {
        async.elapse(const Duration(seconds: 14));
        expect(api.readCount, 1);
        async.elapse(const Duration(seconds: 1));
        expect(api.readCount, 2);
      });
    });

    test('reads every 5 seconds while charging, and slows down once unplugged', () {
      _runRepository(_charging, (async, api, _) {
        async.elapse(const Duration(seconds: 10));
        expect(api.readCount, 3);

        api.answer(batterySnapshot());
        async.elapse(const Duration(seconds: 5));
        expect(api.readCount, 4);
        async.elapse(const Duration(seconds: 14));
        expect(api.readCount, 4);
        async.elapse(const Duration(seconds: 1));
        expect(api.readCount, 5);
      });
    });

    test('a failed read waits the slow interval', () {
      _runRepository(_charging, (async, api, _) {
        api.fail(PlatformException(code: 'channel-error'));
        async.elapse(const Duration(seconds: 5));
        expect(api.readCount, 2);
        async.elapse(const Duration(seconds: 14));
        expect(api.readCount, 2);
        async.elapse(const Duration(seconds: 1));
        expect(api.readCount, 3);
      });
    });
  });

  test('sends a reading only when it changed', () {
    _runRepository(batterySnapshot(), (async, api, results) {
      async.elapse(const Duration(minutes: 1));
      expect(results, hasLength(1));

      api.answer(batterySnapshot(level: 61));
      async.elapse(const Duration(seconds: 15));
      expect(results.map((result) => _battery([result]).level), [62, 61]);
    });
  });

  test('a failed read arrives as a Left, and the same reading after it is sent again', () {
    final failure = PlatformException(code: 'channel-error');
    _runRepository(batterySnapshot(), (async, api, results) {
      api.fail(failure);
      async.elapse(const Duration(seconds: 15));
      api.answer(batterySnapshot());
      async.elapse(const Duration(seconds: 15));

      expect(results, hasLength(3));
      final unknown = results[1].getLeft().toNullable();
      expect(unknown, isA<GDUnknownException>());
      expect(unknown?.error, failure);
      expect(results[2], results[0]);
    });
  });

  group('full time', () {
    test("is Android's estimate from the time of the read, rounded to the minute", () {
      // 09:41:10 + 1 h 23 min 40 s = 11:04:50, shown as 11:05.
      const remaining = Duration(hours: 1, minutes: 23, seconds: 40);
      final snapshot = batterySnapshot(plug: PlatformBatteryPlug.ac, status: PlatformBatteryStatus.charging, chargeTimeRemainingMillis: remaining.inMilliseconds);
      _runRepository(snapshot, (_, _, results) => expect(_battery(results).fullAt, DateTime(2026, 12, 8, 11, 5)));
    });

    test('is not sent again while Android only moves it by seconds', () {
      const remaining = Duration(hours: 1, minutes: 23);
      final snapshot = batterySnapshot(plug: PlatformBatteryPlug.ac, status: PlatformBatteryStatus.charging, chargeTimeRemainingMillis: remaining.inMilliseconds);
      _runRepository(snapshot, (async, api, results) {
        api.answer(
          batterySnapshot(
            plug: PlatformBatteryPlug.ac,
            status: PlatformBatteryStatus.charging,
            chargeTimeRemainingMillis: (remaining - const Duration(seconds: 5)).inMilliseconds,
          ),
        );
        async.elapse(const Duration(seconds: 5));
        expect(results, hasLength(1));
      });
    });

    test('falls back to the rate seen across reads when Android has no estimate', () {
      _runRepository(_chargingAt(60), (async, api, results) {
        for (var level = 61; level <= 63; level++) {
          api.answer(_chargingAt(level));
          async.elapse(const Duration(minutes: 1));
        }
        // Each new level is first read 5 s after it was set: 61% at 09:41:15 → 63% at 09:43:15, 37 min to go → 10:20:15.
        expect(_battery(results).fullAt, DateTime(2026, 12, 8, 10, 20));
        expect(results.map((result) => _battery([result]).fullAt).take(3), everyElement(isNull));
      });
    });

    test("keeps Android's estimate through reads without one, until charging stops", () {
      const remaining = Duration(hours: 1, minutes: 23, seconds: 40);
      final snapshot = batterySnapshot(plug: PlatformBatteryPlug.ac, status: PlatformBatteryStatus.charging, chargeTimeRemainingMillis: remaining.inMilliseconds);
      _runRepository(snapshot, (async, api, results) {
        api.answer(_charging);
        async.elapse(const Duration(seconds: 5));
        expect(_battery(results).fullAt, DateTime(2026, 12, 8, 11, 5));

        api.answer(batterySnapshot());
        async.elapse(const Duration(seconds: 5));
        api.answer(_charging);
        async.elapse(const Duration(seconds: 15));
        expect(_battery(results).chargeState, BatteryChargeState.charging);
        expect(_battery(results).fullAt, isNull);
      });
    });

    test('is empty at 100% even while Android still reports charging and gives an estimate', () {
      final snapshot = batterySnapshot(plug: PlatformBatteryPlug.ac, status: PlatformBatteryStatus.charging, chargeTimeRemainingMillis: 0, level: 100);
      _runRepository(snapshot, (_, _, results) {
        expect(_battery(results).chargeState, BatteryChargeState.charging);
        expect(_battery(results).fullAt, isNull);
      });
    });

    test("Android's kept estimate is dropped at 100% and not shown again below it", () {
      const remaining = Duration(minutes: 10);
      final charging = batterySnapshot(plug: PlatformBatteryPlug.ac, status: PlatformBatteryStatus.charging, chargeTimeRemainingMillis: remaining.inMilliseconds, level: 99);
      _runRepository(charging, (async, api, results) {
        expect(_battery(results).fullAt, isNotNull);

        api.answer(batterySnapshot(plug: PlatformBatteryPlug.ac, status: PlatformBatteryStatus.charging, level: 100));
        async.elapse(const Duration(seconds: 5));
        expect(_battery(results).fullAt, isNull);

        api.answer(batterySnapshot(plug: PlatformBatteryPlug.ac, status: PlatformBatteryStatus.charging, level: 99));
        async.elapse(const Duration(seconds: 5));
        expect(_battery(results).fullAt, isNull);
      });
    });

    test('is empty while not charging, even if Android still gives an estimate', () {
      final snapshot = batterySnapshot(plug: PlatformBatteryPlug.ac, status: PlatformBatteryStatus.full, chargeTimeRemainingMillis: 0);
      _runRepository(snapshot, (_, _, results) => expect(_battery(results).fullAt, isNull));
    });
  });
}

PlatformBatterySnapshot _chargingAt(int level) => batterySnapshot(plug: PlatformBatteryPlug.usb, status: PlatformBatteryStatus.charging, level: level);

// The last reading sent.
BatteryEntity _battery(List<Either<GDException, BatteryEntity>> results) => results.last.getOrElse((failure) => throw StateError('$failure'));

// Watches a repository over a FakeBatteryApi first answering snapshot, in fake time from _start.
void _runRepository(PlatformBatterySnapshot snapshot, void Function(FakeAsync async, FakeBatteryApi api, List<Either<GDException, BatteryEntity>> results) body) {
  fakeAsync((async) {
    final api = FakeBatteryApi(snapshot);
    getIt.registerSingleton(BatteryPlatformDatasource(api));
    final results = <Either<GDException, BatteryEntity>>[];
    final subscription = BatteryRepositoryImpl().watchBattery().listen(results.add);
    async.flushMicrotasks();
    body.call(async, api, results);
    unawaited(subscription.cancel());
    unawaited(getIt.reset());
    async.flushMicrotasks();
  }, initialTime: _start);
}
