import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'weather_refresh_interval_enum.dart';
import 'weather_temperature_unit_enum.dart';

// The user's choices in Settings › Weather; the defaults until the first change.
@immutable
final class WeatherPreferencesEntity with Equatable {
  const WeatherPreferencesEntity({this.refreshInterval = WeatherRefreshInterval.quarterHour, this.unit = WeatherTemperatureUnit.celsius});

  final WeatherRefreshInterval refreshInterval;
  final WeatherTemperatureUnit unit;

  @override
  List<Object?> get props => [refreshInterval, unit];
}
