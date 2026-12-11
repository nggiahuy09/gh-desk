// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_forecast_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeatherForecastModel _$WeatherForecastModelFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WeatherForecastModel', json, ($checkedConvert) {
  final val = WeatherForecastModel(
    $checkedConvert(
      'current',
      (v) => WeatherCurrentModel.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$WeatherForecastModelToJson(
  WeatherForecastModel instance,
) => <String, dynamic>{'current': instance.current.toJson()};

WeatherCurrentModel _$WeatherCurrentModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'WeatherCurrentModel',
      json,
      ($checkedConvert) {
        final val = WeatherCurrentModel(
          temperatureCelsius: $checkedConvert(
            'temperature_2m',
            (v) => (v as num).toDouble(),
          ),
          weatherCode: $checkedConvert(
            'weather_code',
            (v) => (v as num).toInt(),
          ),
          isDay: $checkedConvert(
            'is_day',
            (v) => WeatherCurrentModel._isDayFromJson((v as num).toInt()),
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'temperatureCelsius': 'temperature_2m',
        'weatherCode': 'weather_code',
        'isDay': 'is_day',
      },
    );

Map<String, dynamic> _$WeatherCurrentModelToJson(
  WeatherCurrentModel instance,
) => <String, dynamic>{
  'temperature_2m': instance.temperatureCelsius,
  'weather_code': instance.weatherCode,
  'is_day': WeatherCurrentModel._isDayToJson(instance.isDay),
};
