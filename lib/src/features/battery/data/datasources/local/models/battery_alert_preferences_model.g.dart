// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battery_alert_preferences_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BatteryAlertPreferencesModel _$BatteryAlertPreferencesModelFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BatteryAlertPreferencesModel', json, ($checkedConvert) {
  final val = BatteryAlertPreferencesModel(
    chargeLimitPercent: $checkedConvert(
      'chargeLimitPercent',
      (v) => (v as num?)?.toInt(),
    ),
    hotThresholdCelsius: $checkedConvert(
      'hotThresholdCelsius',
      (v) => (v as num?)?.toInt(),
    ),
    isChargedAlertOn: $checkedConvert('isChargedAlertOn', (v) => v as bool?),
    isHotAlertOn: $checkedConvert('isHotAlertOn', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$BatteryAlertPreferencesModelToJson(
  BatteryAlertPreferencesModel instance,
) => <String, dynamic>{
  'chargeLimitPercent': instance.chargeLimitPercent,
  'hotThresholdCelsius': instance.hotThresholdCelsius,
  'isChargedAlertOn': instance.isChargedAlertOn,
  'isHotAlertOn': instance.isHotAlertOn,
};
