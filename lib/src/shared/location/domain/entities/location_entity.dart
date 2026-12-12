import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

// Where the weather is for: the phone's position, or a city the user picked.
@immutable
sealed class LocationEntity with Equatable {
  const LocationEntity({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}

// Rounded to 0.01° (about 1 km): enough for the weather, and the exact position never leaves the phone.
final class DeviceLocationEntity extends LocationEntity {
  const DeviceLocationEntity({required super.latitude, required super.longitude});
}

final class CityLocationEntity extends LocationEntity {
  const CityLocationEntity({required super.latitude, required super.longitude, required this.name});

  final String name;

  @override
  List<Object?> get props => [...super.props, name];
}
