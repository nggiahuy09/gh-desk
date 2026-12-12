import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'air_quality_model.g.dart';

// An Open-Meteo air-quality answer; only the blocks the app asks for.
@immutable
@JsonSerializable()
final class AirQualityModel with Equatable {
  const AirQualityModel(this.current);

  factory AirQualityModel.fromJson(Map<String, Object?> json) => _$AirQualityModelFromJson(json);

  final AirQualityCurrentModel current;

  @override
  List<Object?> get props => [current];

  Map<String, Object?> toJson() => _$AirQualityModelToJson(this);
}

// The `current` block: the hourly US AQI (0–500, above 500 in extreme smoke).
@immutable
@JsonSerializable()
final class AirQualityCurrentModel with Equatable {
  const AirQualityCurrentModel(this.usAqi);

  factory AirQualityCurrentModel.fromJson(Map<String, Object?> json) => _$AirQualityCurrentModelFromJson(json);

  @JsonKey(name: 'us_aqi', fromJson: _usAqiFromJson)
  final int usAqi;

  // Takes the raw value, so 91.5 or -1 is rejected instead of being cut to an int.
  static int _usAqiFromJson(Object? value) => switch (value) {
    final int aqi when aqi >= 0 => aqi,
    _ => throw FormatException('us_aqi must be a whole number from 0, got $value'),
  };

  @override
  List<Object?> get props => [usAqi];

  Map<String, Object?> toJson() => _$AirQualityCurrentModelToJson(this);
}
