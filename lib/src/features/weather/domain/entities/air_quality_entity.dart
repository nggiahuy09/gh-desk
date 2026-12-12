import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

@immutable
final class AirQualityEntity with Equatable {
  const AirQualityEntity(this.fetchedAt, this.usAqi, {required this.isStale});

  // When the app got it from Open-Meteo, for the "updated at" label.
  final DateTime fetchedAt;
  // US AQI: 0–500, above 500 in extreme smoke.
  final int usAqi;
  // Past its TTL: the last value for this place, served because a new fetch failed.
  final bool isStale;

  @override
  List<Object?> get props => [fetchedAt, usAqi, isStale];
}
