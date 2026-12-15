import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../base/gateway/notification/gd_notification_service.dart';
import '../../../../../di/di.dart';
import '../../domain/entities/battery_alert_enum.dart';
import '../../domain/entities/battery_alert_preferences_entity.dart';
import '../../domain/entities/battery_entity.dart';
import '../../domain/repositories/battery_alert_repo.dart';
import '../datasources/local/battery_alert_settings_local_datasrc.dart';
import '../datasources/platform/battery_alert_notification_datasrc.dart';
import 'battery_alert_repo_mapper.dart';

final class BatteryAlertRepositoryImpl extends BatteryAlertRepository with GDRepository {
  final BatteryAlertNotificationDatasource _notifications = getIt.get<BatteryAlertNotificationDatasource>();
  final BatteryAlertSettingsLocalDatasource _settings = getIt.get<BatteryAlertSettingsLocalDatasource>();

  // Stored by name: renaming a BatteryAlert value forgets that it was raised, which at worst alerts once more.
  @override
  Future<Either<GDException, Set<BatteryAlert>>> readRaisedAlerts() => guard(() async {
    final names = await _settings.readRaisedAlerts();
    return BatteryAlert.values.where((alert) => names.contains(alert.name)).toSet();
  });

  @override
  Future<Either<GDException, void>> savePreferences(BatteryAlertPreferencesEntity preferences) => guard(() async {
    await _settings.writePreferences(preferences.toModel());
  });

  @override
  Future<Either<GDException, void>> saveRaisedAlerts(Set<BatteryAlert> alerts) => guard(() async {
    await _settings.writeRaisedAlerts([for (final alert in alerts) alert.name]);
  });

  @override
  Future<Either<GDException, void>> show(BatteryAlert alert, BatteryEntity battery) => guard(() {
    switch (alert) {
      case BatteryAlert.hot:
        // Android can report overheating with no temperature to quote.
        final temperature = battery.temperatureCelsius?.round();
        return _notifications.show(
          kind: GDNotificationKind.batteryHot,
          body: (strings) => temperature == null ? strings.batteryOverheatAlertBody : strings.batteryHotAlertBody(temperature),
          title: (strings) => strings.batteryHotAlertTitle,
        );
      case BatteryAlert.charged:
        // The tracker raises this alert only for a reading with a level.
        final level = ArgumentError.checkNotNull(battery.level, 'battery.level');
        return _notifications.show(
          kind: GDNotificationKind.batteryFull,
          body: (strings) => strings.batteryChargedAlertBody,
          title: (strings) => strings.batteryChargedAlertTitle(level),
        );
    }
  });

  @override
  Stream<Either<GDException, BatteryAlertPreferencesEntity>> watchPreferences() => guardStream(_settings.watchPreferences().map((model) => model.toDomain()));
}
