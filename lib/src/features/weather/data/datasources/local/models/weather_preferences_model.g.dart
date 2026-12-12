// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_preferences_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeatherPreferencesModel _$WeatherPreferencesModelFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WeatherPreferencesModel', json, ($checkedConvert) {
  final val = WeatherPreferencesModel(
    unit: $checkedConvert('unit', (v) => v as String?),
    refreshMinutes: $checkedConvert(
      'refreshMinutes',
      (v) => (v as num?)?.toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$WeatherPreferencesModelToJson(
  WeatherPreferencesModel instance,
) => <String, dynamic>{
  'unit': instance.unit,
  'refreshMinutes': instance.refreshMinutes,
};
