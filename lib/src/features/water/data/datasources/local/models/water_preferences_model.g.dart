// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'water_preferences_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaterPreferencesModel _$WaterPreferencesModelFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WaterPreferencesModel', json, ($checkedConvert) {
  final val = WaterPreferencesModel(
    glassMl: $checkedConvert('glassMl', (v) => (v as num?)?.toInt()),
    goalMl: $checkedConvert('goalMl', (v) => (v as num?)?.toInt()),
  );
  return val;
});

Map<String, dynamic> _$WaterPreferencesModelToJson(
  WaterPreferencesModel instance,
) => <String, dynamic>{'glassMl': instance.glassMl, 'goalMl': instance.goalMl};
