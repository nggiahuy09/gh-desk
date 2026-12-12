import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

// A place the city search found, with the province or country that tells places of the same name apart.
@immutable
final class WeatherCityEntity with Equatable {
  const WeatherCityEntity({required this.name, required this.latitude, required this.longitude, this.region});

  final String name;
  // Null when Open-Meteo knows neither the province nor the country.
  final String? region;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [name, region, latitude, longitude];
}
