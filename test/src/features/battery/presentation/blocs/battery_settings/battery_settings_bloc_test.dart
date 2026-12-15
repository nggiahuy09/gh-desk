import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alert_preferences_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alerts_module.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_charge_limit_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_hot_threshold_enum.dart';
import 'package:gh_deck/src/features/battery/domain/repositories/battery_alert_repo.dart';
import 'package:gh_deck/src/features/battery/presentation/blocs/battery_settings/battery_settings_bloc.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_kind_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';
import 'package:logging/logging.dart';

import '../../../../../../helpers/fake_battery_repo.dart';
import '../../../../../../helpers/fake_feature_registry.dart';
import '../../../../../../helpers/fake_permission_repo.dart';
import '../../../../../../helpers/log_capture.dart';

const _changed = BatteryAlertPreferencesEntity(chargeLimit: BatteryChargeLimit.percent80, hotThreshold: BatteryHotThreshold.celsius42, isChargedAlertOn: false);
final _failure = GDUnknownException(StateError('disk full'), StackTrace.empty);

void main() {
  late FakeFeatureRegistryRepository modules;

  setUp(() {
    modules = FakeFeatureRegistryRepository();
    registerFeatureRegistry(const [batteryAlertsModule], modules, FakePermissionRepository({PermissionKind.postNotifications: PermissionStatus.granted}));
  });

  test('starts with the defaults and the module off, then shows the stored preferences', () async {
    getIt.registerSingleton<BatteryAlertRepository>(FakeBatteryAlertRepository(preferences: _changed));
    final bloc = BatterySettingsBloc();
    addTearDown(bloc.close);
    expect(bloc.state, const BatterySettingsLoadingState());

    await pumpEventQueue();

    expect(bloc.state, const BatterySettingsLoadedState(preferences: _changed, isModuleActive: false));
  });

  test('says when the Battery alerts module runs', () async {
    getIt.registerSingleton<BatteryAlertRepository>(FakeBatteryAlertRepository());
    final bloc = await _openBloc();

    await modules.setEnabled(batteryAlertsModule.id, isEnabled: true);
    await pumpEventQueue();

    expect(bloc.state.isModuleActive, isTrue);
  });

  test('a failed module status read keeps the settings and the last hint, and is only a warning', () async {
    final records = captureLogs();
    getIt.registerSingleton<BatteryAlertRepository>(FakeBatteryAlertRepository(preferences: _changed));
    final bloc = await _openBloc();
    await modules.setEnabled(batteryAlertsModule.id, isEnabled: true);
    await pumpEventQueue();

    modules.emitFailure(_failure);
    await pumpEventQueue();

    expect(bloc.state, const BatterySettingsLoadedState(preferences: _changed, isModuleActive: true));
    expect(records.where((record) => record.level == Level.SEVERE), isEmpty);
    expect(records.where((record) => record.level == Level.WARNING), isNotEmpty);
  });

  test('a change is saved at once and shown while it saves', () async {
    final alerts = FakeBatteryAlertRepository();
    getIt.registerSingleton<BatteryAlertRepository>(alerts);
    final bloc = await _openBloc();
    final states = expectLater(
      bloc.stream,
      emitsInOrder([
        const BatterySettingsSavingState(preferences: _changed, isModuleActive: false),
        const BatterySettingsLoadedState(preferences: _changed, isModuleActive: false),
      ]),
    );

    bloc.add(
      BatterySettingsChangeEvent(
        chargeLimit: _changed.chargeLimit,
        hotThreshold: _changed.hotThreshold,
        isChargedAlertOn: _changed.isChargedAlertOn,
        isHotAlertOn: _changed.isHotAlertOn,
      ),
    );

    await states;
    expect(alerts.saved, [_changed]);
  });

  test('a failed save goes back to what was shown, and is logged', () async {
    final records = captureLogs();
    getIt.registerSingleton<BatteryAlertRepository>(FakeBatteryAlertRepository(saveAnswer: Left(_failure)));
    final bloc = await _openBloc();

    bloc.add(
      BatterySettingsChangeEvent(
        chargeLimit: _changed.chargeLimit,
        hotThreshold: _changed.hotThreshold,
        isChargedAlertOn: _changed.isChargedAlertOn,
        isHotAlertOn: _changed.isHotAlertOn,
      ),
    );
    await pumpEventQueue();

    expect(bloc.state, const BatterySettingsSaveErrorState(preferences: BatteryAlertPreferencesEntity(), isModuleActive: false));
    expect(records.singleWhere((record) => record.level == Level.SEVERE).message, 'Saving battery settings failed');
  });
}

Future<BatterySettingsBloc> _openBloc() async {
  final bloc = BatterySettingsBloc();
  addTearDown(bloc.close);
  await pumpEventQueue();
  return bloc;
}
