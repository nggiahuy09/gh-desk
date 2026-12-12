// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_weather_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CachedForecastModel _$CachedForecastModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CachedForecastModel', json, ($checkedConvert) {
      final val = CachedForecastModel(
        forecast: $checkedConvert(
          'forecast',
          (v) => WeatherForecastModel.fromJson(v as Map<String, dynamic>),
        ),
        latitude: $checkedConvert('latitude', (v) => (v as num).toDouble()),
        longitude: $checkedConvert('longitude', (v) => (v as num).toDouble()),
      );
      return val;
    });

Map<String, dynamic> _$CachedForecastModelToJson(
  CachedForecastModel instance,
) => <String, dynamic>{
  'forecast': instance.forecast.toJson(),
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};

CachedAirQualityModel _$CachedAirQualityModelFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CachedAirQualityModel', json, ($checkedConvert) {
  final val = CachedAirQualityModel(
    airQuality: $checkedConvert(
      'airQuality',
      (v) => AirQualityModel.fromJson(v as Map<String, dynamic>),
    ),
    latitude: $checkedConvert('latitude', (v) => (v as num).toDouble()),
    longitude: $checkedConvert('longitude', (v) => (v as num).toDouble()),
  );
  return val;
});

Map<String, dynamic> _$CachedAirQualityModelToJson(
  CachedAirQualityModel instance,
) => <String, dynamic>{
  'airQuality': instance.airQuality.toJson(),
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};
