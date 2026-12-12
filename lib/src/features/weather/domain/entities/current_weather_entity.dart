import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'weather_condition_enum.dart';

@immutable
final class CurrentWeatherEntity with Equatable {
  const CurrentWeatherEntity({required this.condition, required this.fetchedAt, required this.temperatureCelsius, required this.isDay, required this.isStale});

  final WeatherCondition condition;
  // When the app got it from Open-Meteo, for the "updated at" label.
  final DateTime fetchedAt;
  final double temperatureCelsius;
  final bool isDay;
  // Past its TTL: the last value for this place, served because a new fetch failed.
  final bool isStale;

  @override
  List<Object?> get props => [condition, fetchedAt, temperatureCelsius, isDay, isStale];
}
