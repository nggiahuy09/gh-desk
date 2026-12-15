import '../../domain/entities/battery_alert_preferences_entity.dart';
import '../../domain/entities/battery_charge_limit_enum.dart';
import '../../domain/entities/battery_hot_threshold_enum.dart';
import '../datasources/local/models/battery_alert_preferences_model.dart';

extension BatteryAlertPreferencesModelMapper on BatteryAlertPreferencesModel? {
  BatteryAlertPreferencesEntity toDomain() => BatteryAlertPreferencesEntity(
    chargeLimit: BatteryChargeLimit.fromStored(this?.chargeLimitPercent),
    hotThreshold: BatteryHotThreshold.fromStored(this?.hotThresholdCelsius),
    isChargedAlertOn: this?.isChargedAlertOn ?? true,
    isHotAlertOn: this?.isHotAlertOn ?? true,
  );
}

extension BatteryAlertPreferencesEntityMapper on BatteryAlertPreferencesEntity {
  BatteryAlertPreferencesModel toModel() => BatteryAlertPreferencesModel(
    chargeLimitPercent: chargeLimit.toStored(),
    hotThresholdCelsius: hotThreshold.toStored(),
    isChargedAlertOn: isChargedAlertOn,
    isHotAlertOn: isHotAlertOn,
  );
}
