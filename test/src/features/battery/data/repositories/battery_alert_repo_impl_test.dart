import 'dart:ui';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/base/gateway/notification/gd_notification_service.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/battery/data/datasources/local/battery_alert_settings_local_datasrc.dart';
import 'package:gh_deck/src/features/battery/data/datasources/platform/battery_alert_notification_datasrc.dart';
import 'package:gh_deck/src/features/battery/data/repositories/battery_alert_repo_impl.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alert_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alert_preferences_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_charge_limit_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_charge_state_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_health_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_hot_threshold_enum.dart';

import '../../../../../helpers/fake_notification_plugin.dart';

const _hot = BatteryEntity(chargeState: BatteryChargeState.charging, health: BatteryHealth.good, fullAt: null, temperatureCelsius: 41.4, level: 62, isPresent: true);
const _full = BatteryEntity(chargeState: BatteryChargeState.full, health: BatteryHealth.good, fullAt: null, temperatureCelsius: 33.0, level: 100, isPresent: true);

void main() {
  late GDDatabase database;
  late FakeNotificationPlugin plugin;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    plugin = FakeNotificationPlugin(isEnabled: true);
    addTearDown(database.close);
    addTearDown(getIt.reset);
  });

  group('preferences', () {
    test('are the defaults while nothing is stored: both alerts on, 40 °C and 100%', () async {
      expect(await _repositoryIn(database, plugin, 'en').watchPreferences().first, const Right<GDException, BatteryAlertPreferencesEntity>(BatteryAlertPreferencesEntity()));
    });

    test('a save is stored under battery.alerts and sent to watchers', () async {
      const preferences = BatteryAlertPreferencesEntity(
        chargeLimit: BatteryChargeLimit.percent80,
        hotThreshold: BatteryHotThreshold.celsius42,
        isChargedAlertOn: false,
      );
      final repository = _repositoryIn(database, plugin, 'en');
      // Drift sends the first value once the query has run, which may already be after the write.
      final watched = expectLater(repository.watchPreferences(), emitsThrough(const Right<GDException, BatteryAlertPreferencesEntity>(preferences)));

      expect(await repository.savePreferences(preferences), const Right<GDException, void>(null));
      await watched;
      expect(await database.settingsDao.read('battery.alerts', (json) => json), {
        'chargeLimitPercent': 80,
        'hotThresholdCelsius': 42,
        'isChargedAlertOn': false,
        'isHotAlertOn': true,
      });
    });

    test('a stored value it cannot read gives the defaults', () async {
      await database.settingsDao.write('battery.alerts', 'not a map');

      expect(await _repositoryIn(database, plugin, 'en').watchPreferences().first, const Right<GDException, BatteryAlertPreferencesEntity>(BatteryAlertPreferencesEntity()));
    });
  });

  group('raised alerts', () {
    test('are none while nothing is stored', () async {
      expect((await _repositoryIn(database, plugin, 'en').readRaisedAlerts()).toNullable(), isEmpty);
    });

    test('are stored by name under battery.alerts.raised and read back', () async {
      final repository = _repositoryIn(database, plugin, 'en');

      expect(await repository.saveRaisedAlerts({BatteryAlert.hot, BatteryAlert.charged}), const Right<GDException, void>(null));

      expect(await database.settingsDao.read('battery.alerts.raised', (json) => json), ['hot', 'charged']);
      expect((await repository.readRaisedAlerts()).toNullable(), {BatteryAlert.hot, BatteryAlert.charged});
    });

    test('a name the app does not know, or a value of another shape, is left out', () async {
      final repository = _repositoryIn(database, plugin, 'en');

      await database.settingsDao.write('battery.alerts.raised', ['hot', 'cold', 3]);
      expect((await repository.readRaisedAlerts()).toNullable(), {BatteryAlert.hot});

      await database.settingsDao.write('battery.alerts.raised', {'hot': true});
      expect((await repository.readRaisedAlerts()).toNullable(), isEmpty);
    });
  });

  group('show', () {
    test('a hot alert quotes the rounded temperature', () async {
      expect(await _repositoryIn(database, plugin, 'en').show(BatteryAlert.hot, _hot), const Right<GDException, void>(null));

      final shown = plugin.shown.single;
      expect(shown.id, GDNotificationKind.batteryHot.id);
      expect(shown.title, 'Battery is hot');
      expect(shown.body, '41°C. Unplug the charger or move the phone somewhere cooler.');
      expect(shown.details?.channelId, 'alerts');
    });

    test("Android's overheat with no temperature says so instead", () async {
      const battery = BatteryEntity(chargeState: BatteryChargeState.charging, health: BatteryHealth.overheat, fullAt: null, temperatureCelsius: null, level: 62, isPresent: true);

      await _repositoryIn(database, plugin, 'en').show(BatteryAlert.hot, battery);

      expect(plugin.shown.single.body, 'Android reports the battery is overheating. Unplug the charger or move the phone somewhere cooler.');
    });

    test('a charged alert quotes the level, under its own id', () async {
      await _repositoryIn(database, plugin, 'en').show(BatteryAlert.charged, _full);

      final shown = plugin.shown.single;
      expect(shown.id, GDNotificationKind.batteryFull.id);
      expect((shown.title, shown.body), ('Battery at 100%', 'You can unplug the charger.'));
    });

    test('the text follows the phone language', () async {
      final repository = _repositoryIn(database, plugin, 'vi');

      await repository.show(BatteryAlert.hot, _hot);
      await repository.show(BatteryAlert.charged, _full);

      expect(plugin.shown.map((shown) => shown.title), ['Pin đang nóng', 'Pin đã đạt 100%']);
    });

    test('a charged alert for a reading with no level fails as a Left', () async {
      const battery = BatteryEntity(chargeState: BatteryChargeState.full, health: BatteryHealth.good, fullAt: null, temperatureCelsius: 33.0, level: null, isPresent: true);

      expect((await _repositoryIn(database, plugin, 'en').show(BatteryAlert.charged, battery)).isLeft(), isTrue);
      expect(plugin.shown, isEmpty);
    });
  });
}

// The repository over a real settings table in memory and the notification service over a fake plugin, in the given language.
BatteryAlertRepositoryImpl _repositoryIn(GDDatabase database, FakeNotificationPlugin plugin, String languageCode) {
  getIt
    ..registerSingleton(BatteryAlertSettingsLocalDatasource(database.settingsDao))
    ..registerSingleton(BatteryAlertNotificationDatasource(GDNotificationService(plugin, () => [Locale(languageCode)])));
  return BatteryAlertRepositoryImpl();
}
