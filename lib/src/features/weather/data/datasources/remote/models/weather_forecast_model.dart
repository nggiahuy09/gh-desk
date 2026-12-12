import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'weather_forecast_model.g.dart';

// An Open-Meteo forecast answer; only the blocks the app asks for.
@immutable
@JsonSerializable()
final class WeatherForecastModel with Equatable {
  const WeatherForecastModel(this.current);

  factory WeatherForecastModel.fromJson(Map<String, Object?> json) => _$WeatherForecastModelFromJson(json);

  final WeatherCurrentModel current;

  @override
  List<Object?> get props => [current];

  Map<String, Object?> toJson() => _$WeatherForecastModelToJson(this);
}

// The `current` block: conditions now, in Celsius.
@immutable
@JsonSerializable()
final class WeatherCurrentModel with Equatable {
  const WeatherCurrentModel(this.temperatureCelsius, this.weatherCode, {required this.isDay});

  factory WeatherCurrentModel.fromJson(Map<String, Object?> json) => _$WeatherCurrentModelFromJson(json);

  @JsonKey(name: 'temperature_2m')
  final double temperatureCelsius;
  // WMO weather interpretation code (0 clear sky … 99 thunderstorm with heavy hail).
  @JsonKey(name: 'weather_code', fromJson: _weatherCodeFromJson)
  final int weatherCode;
  @JsonKey(name: 'is_day', fromJson: _isDayFromJson, toJson: _isDayToJson)
  final bool isDay;

  // Both take the raw value, so 3.5 or 0.5 is rejected instead of being cut to an int.
  static int _weatherCodeFromJson(Object? value) => switch (value) {
    final int code when code >= 0 => code,
    _ => throw FormatException('weather_code must be a whole number from 0, got $value'),
  };

  static bool _isDayFromJson(Object? value) => switch (value) {
    final int flag when flag == 0 || flag == 1 => flag == 1,
    _ => throw FormatException('is_day must be 0 or 1, got $value'),
  };

  static int _isDayToJson(bool isDay) => isDay ? 1 : 0;

  @override
  List<Object?> get props => [temperatureCelsius, weatherCode, isDay];

  Map<String, Object?> toJson() => _$WeatherCurrentModelToJson(this);
}
