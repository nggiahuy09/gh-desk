import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

import '../../remote/models/air_quality_model.dart';
import '../../remote/models/weather_forecast_model.dart';

part 'cached_weather_model.g.dart';

// A forecast as stored in the cache, with the place it was asked for: the cache key holds no location.
@immutable
@JsonSerializable()
final class CachedForecastModel with Equatable {
  const CachedForecastModel({required this.forecast, required this.latitude, required this.longitude});

  factory CachedForecastModel.fromJson(Map<String, Object?> json) => _$CachedForecastModelFromJson(json);

  final WeatherForecastModel forecast;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [forecast, latitude, longitude];

  Map<String, Object?> toJson() => _$CachedForecastModelToJson(this);
}

// An air-quality answer as stored in the cache, with the place it was asked for.
@immutable
@JsonSerializable()
final class CachedAirQualityModel with Equatable {
  const CachedAirQualityModel({required this.airQuality, required this.latitude, required this.longitude});

  factory CachedAirQualityModel.fromJson(Map<String, Object?> json) => _$CachedAirQualityModelFromJson(json);

  final AirQualityModel airQuality;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [airQuality, latitude, longitude];

  Map<String, Object?> toJson() => _$CachedAirQualityModelToJson(this);
}
