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

  Map<String, Object?> toJson() => _$WeatherForecastModelToJson(this);

  @override
  List<Object?> get props => [current];
}

// The `current` block: conditions now, in Celsius.
@immutable
@JsonSerializable()
final class WeatherCurrentModel with Equatable {
  const WeatherCurrentModel({required this.temperatureCelsius, required this.weatherCode, required this.isDay});

  factory WeatherCurrentModel.fromJson(Map<String, Object?> json) => _$WeatherCurrentModelFromJson(json);

  @JsonKey(name: 'temperature_2m')
  final double temperatureCelsius;
  // WMO weather interpretation code (0 clear sky … 99 thunderstorm with heavy hail).
  @JsonKey(name: 'weather_code')
  final int weatherCode;
  @JsonKey(name: 'is_day', fromJson: _isDayFromJson, toJson: _isDayToJson)
  final bool isDay;

  static bool _isDayFromJson(int value) => switch (value) {
    0 => false,
    1 => true,
    _ => throw FormatException('is_day must be 0 or 1, got $value'),
  };

  static int _isDayToJson(bool isDay) => isDay ? 1 : 0;

  Map<String, Object?> toJson() => _$WeatherCurrentModelToJson(this);

  @override
  List<Object?> get props => [temperatureCelsius, weatherCode, isDay];
}
