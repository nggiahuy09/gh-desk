import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'city_model.g.dart';

// The city picked in Settings, as stored under location.city.
@immutable
@JsonSerializable()
final class CityModel with Equatable {
  const CityModel({required this.name, required this.latitude, required this.longitude});

  factory CityModel.fromJson(Map<String, Object?> json) => _$CityModelFromJson(json);

  final String name;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [name, latitude, longitude];

  Map<String, Object?> toJson() => _$CityModelToJson(this);
}
