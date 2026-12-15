import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/battery_alert_enum.dart';
import '../entities/battery_alert_preferences_entity.dart';
import '../entities/battery_entity.dart';

abstract class BatteryAlertRepository {
  Future<Either<GDException, void>> savePreferences(BatteryAlertPreferencesEntity preferences);

  // Posts the alert as a notification on the Alerts channel, replacing its own earlier one; the text follows the phone language.
  Future<Either<GDException, void>> show(BatteryAlert alert, BatteryEntity battery);

  // The stored preferences now, then again on every change; the defaults while nothing is stored.
  Stream<Either<GDException, BatteryAlertPreferencesEntity>> watchPreferences();
}
