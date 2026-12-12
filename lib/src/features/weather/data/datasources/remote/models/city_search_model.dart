import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'city_search_model.g.dart';

// An Open-Meteo city search answer, best match first.
@immutable
@JsonSerializable()
final class CitySearchModel with Equatable {
  const CitySearchModel(this.results);

  factory CitySearchModel.fromJson(Map<String, Object?> json) => _$CitySearchModelFromJson(json);

  // Open-Meteo leaves the key out when nothing matches.
  @JsonKey(defaultValue: <CitySearchResultModel>[])
  final List<CitySearchResultModel> results;

  @override
  List<Object?> get props => [results];

  Map<String, Object?> toJson() => _$CitySearchModelToJson(this);
}

// One matching place; the region and country are missing for some.
@immutable
@JsonSerializable()
final class CitySearchResultModel with Equatable {
  const CitySearchResultModel({required this.name, required this.latitude, required this.longitude, this.admin1, this.country});

  factory CitySearchResultModel.fromJson(Map<String, Object?> json) => _$CitySearchResultModelFromJson(json);

  // The province or state.
  final String? admin1;
  final String? country;
  final String name;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [admin1, country, name, latitude, longitude];

  Map<String, Object?> toJson() => _$CitySearchResultModelToJson(this);
}
