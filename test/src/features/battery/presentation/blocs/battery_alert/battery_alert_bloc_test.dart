import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alert_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alert_preferences_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alerts_module.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_charge_limit_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_charge_state_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_health_enum.dart';
import 'package:gh_deck/src/features/battery/domain/repositories/battery_alert_repo.dart';
import 'package:gh_deck/src/features/battery/domain/repositories/battery_repo.dart';
import 'package:gh_deck/src/features/battery/presentation/blocs/battery_alert/battery_alert_bloc.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_kind_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';

import '../../../../../../helpers/fake_battery_repo.dart';
import '../../../../../../helpers/fake_feature_registry.dart';
import '../../../../../../helpers/fake_permission_repo.dart';

const _hot = BatteryEntity(chargeState: BatteryChargeState.discharging, health: BatteryHealth.good, fullAt: null, temperatureCelsius: 41.0, level: 62, isPresent: true);
const _cool = BatteryEntity(chargeState: BatteryChargeState.discharging, health: BatteryHealth.good, fullAt: null, temperatureCelsius: 31.0, level: 62, isPresent: true);
const _atEighty = BatteryEntity(chargeState: BatteryChargeState.charging, health: BatteryHealth.good, fullAt: null, temperatureCelsius: 31.0, level: 80, isPresent: true);

// Sends only what the test adds, to whichever watch is running.
final class _ManualBatteryRepository extends BatteryRepository {
  final _readings = StreamController<Either<GDException, BatteryEntity>>.broadcast();

  bool get hasListener => _readings.hasListener;

  void add(Either<GDException, BatteryEntity> reading) => _readings.add(reading);

  @override
  Stream<Either<GDException, BatteryEntity>> watchBattery() => _readings.stream;
}

// Fails on listen and again each time a paused listener resumes, as a failed drift query does and as the battery poller reads.
final class _FailingBatteryRepository extends BatteryRepository {
  int readCount = 0;

  void _fail(MultiStreamController<Either<GDException, BatteryEntity>> controller) {
    // Enough to show a loop without hanging the test.
    if (++readCount <= 10) controller.add(Left(GDUnknownException(StateError('channel-error'), StackTrace.empty)));
  }

  @override
  Stream<Either<GDException, BatteryEntity>> watchBattery() => Stream.multi((controller) {
    controller.onResume = () => _fail(controller);
    _fail(controller);
  });
}

void main() {
  late _ManualBatteryRepository battery;
  late FakeBatteryAlertRepository alerts;
  late FakeFeatureRegistryRepository modules;
  late FakePermissionRepository permissions;

  // The module is switched on and notifications are allowed unless a test changes that.
  setUp(() async {
    battery = _ManualBatteryRepository();
    alerts = FakeBatteryAlertRepository(preferences: const BatteryAlertPreferencesEntity(chargeLimit: BatteryChargeLimit.percent80));
    modules = FakeFeatureRegistryRepository();
    permissions = FakePermissionRepository({PermissionKind.postNotifications: PermissionStatus.granted});
    registerFeatureRegistry(const [batteryAlertsModule], modules, permissions);
    getIt
      ..registerSingleton<BatteryRepository>(battery)
      ..registerSingleton<BatteryAlertRepository>(alerts);
    await modules.setEnabled(batteryAlertsModule.id, isEnabled: true);
  });

  test('with the module active it watches and posts a hot alert once while the battery stays hot', () async {
    final bloc = await _openBloc();
    expect(bloc.state, const BatteryAlertWatchingState());

    battery
      ..add(const Right(_hot))
      ..add(const Right(_hot));
    await pumpEventQueue();

    expect(alerts.shown, [(BatteryAlert.hot, _hot)]);
  });

  test('follows Settings › Battery: a charged alert at the 80% limit', () async {
    await _openBloc();

    battery.add(const Right(_atEighty));
    await pumpEventQueue();

    expect(alerts.shown, [(BatteryAlert.charged, _atEighty)]);
  });

  test('a change in Settings › Battery applies to the next reading', () async {
    await _openBloc();
    battery.add(const Right(_hot));
    await pumpEventQueue();

    await alerts.savePreferences(const BatteryAlertPreferencesEntity(isHotAlertOn: false));
    battery
      ..add(const Right(_cool))
      ..add(const Right(_hot));
    await pumpEventQueue();

    expect(alerts.shown, [(BatteryAlert.hot, _hot)]);
  });

  test('an app restart while the battery stays hot does not alert again', () async {
    final before = await _openBloc();
    battery.add(const Right(_hot));
    await pumpEventQueue();
    await before.close();

    await _openBloc();
    battery.add(const Right(_hot));
    await pumpEventQueue();

    expect(alerts.shown, [(BatteryAlert.hot, _hot)]);
    expect(alerts.raised, {BatteryAlert.hot});
  });

  test('cooling down is remembered too, so after a restart the next hot spell alerts', () async {
    final before = await _openBloc();
    battery
      ..add(const Right(_hot))
      ..add(const Right(_cool));
    await pumpEventQueue();
    await before.close();
    expect(alerts.raised, isEmpty);

    await _openBloc();
    battery.add(const Right(_hot));
    await pumpEventQueue();

    expect(alerts.shown, [(BatteryAlert.hot, _hot), (BatteryAlert.hot, _hot)]);
  });

  test('switched off it stops watching the battery and posts nothing', () async {
    final bloc = await _openBloc();

    await modules.setEnabled(batteryAlertsModule.id, isEnabled: false);
    await pumpEventQueue();
    battery.add(const Right(_hot));
    await pumpEventQueue();

    expect(bloc.state, const BatteryAlertIdleState());
    expect(battery.hasListener, isFalse);
    expect(alerts.shown, isEmpty);
    expect(alerts.raised, isEmpty);
  });

  // Switching off forgets what was raised. The user switches in Settings, so off and on arrive apart.
  test('switched on again while hot it posts once more, with a fresh start', () async {
    await _openBloc();
    battery.add(const Right(_hot));
    await pumpEventQueue();

    await modules.setEnabled(batteryAlertsModule.id, isEnabled: false);
    await pumpEventQueue();
    await modules.setEnabled(batteryAlertsModule.id, isEnabled: true);
    await pumpEventQueue();
    battery.add(const Right(_hot));
    await pumpEventQueue();

    expect(alerts.shown, [(BatteryAlert.hot, _hot), (BatteryAlert.hot, _hot)]);
  });

  test('without the notification permission the module is not active and nothing is watched', () async {
    permissions.setStatus(PermissionKind.postNotifications, PermissionStatus.denied);
    final bloc = await _openBloc();

    battery.add(const Right(_hot));
    await pumpEventQueue();

    expect(bloc.state, const BatteryAlertIdleState());
    expect(alerts.shown, isEmpty);
  });

  test('a failed battery read posts nothing and the next reading still counts', () async {
    await _openBloc();

    battery
      ..add(Left(GDUnknownException(StateError('channel-error'), StackTrace.empty)))
      ..add(const Right(_hot));
    await pumpEventQueue();

    expect(alerts.shown, [(BatteryAlert.hot, _hot)]);
  });

  test('a source that fails again on every resume is not read in a loop', () async {
    final failing = _FailingBatteryRepository();
    await getIt.unregister<BatteryRepository>();
    getIt.registerSingleton<BatteryRepository>(failing);

    await _openBloc();
    await pumpEventQueue(times: 100);

    expect(failing.readCount, 1);
  });
}

Future<BatteryAlertBloc> _openBloc() async {
  final bloc = BatteryAlertBloc();
  addTearDown(bloc.close);
  await pumpEventQueue();
  return bloc;
}
