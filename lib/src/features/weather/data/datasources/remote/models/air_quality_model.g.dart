// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'air_quality_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AirQualityModel _$AirQualityModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AirQualityModel', json, ($checkedConvert) {
      final val = AirQualityModel(
        $checkedConvert(
          'current',
          (v) => AirQualityCurrentModel.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AirQualityModelToJson(AirQualityModel instance) =>
    <String, dynamic>{'current': instance.current.toJson()};

AirQualityCurrentModel _$AirQualityCurrentModelFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AirQualityCurrentModel', json, ($checkedConvert) {
  final val = AirQualityCurrentModel(
    $checkedConvert('us_aqi', (v) => AirQualityCurrentModel._usAqiFromJson(v)),
  );
  return val;
}, fieldKeyMap: const {'usAqi': 'us_aqi'});

Map<String, dynamic> _$AirQualityCurrentModelToJson(
  AirQualityCurrentModel instance,
) => <String, dynamic>{'us_aqi': instance.usAqi};
