import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'weather_preferences_model.g.dart';

// Settings › Weather as stored under weather.preferences; a missing value means the default.
@immutable
@JsonSerializable()
final class WeatherPreferencesModel with Equatable {
  const WeatherPreferencesModel({this.unit, this.refreshMinutes});

  factory WeatherPreferencesModel.fromJson(Map<String, Object?> json) => _$WeatherPreferencesModelFromJson(json);

  final String? unit;
  final int? refreshMinutes;

  @override
  List<Object?> get props => [unit, refreshMinutes];

  Map<String, Object?> toJson() => _$WeatherPreferencesModelToJson(this);
}
