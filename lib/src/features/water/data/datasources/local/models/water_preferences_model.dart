import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'water_preferences_model.g.dart';

// The daily goal and glass size as stored under water.preferences; a missing value means the default.
@immutable
@JsonSerializable()
final class WaterPreferencesModel with Equatable {
  const WaterPreferencesModel({this.glassMl, this.goalMl});

  factory WaterPreferencesModel.fromJson(Map<String, Object?> json) => _$WaterPreferencesModelFromJson(json);

  final int? glassMl;
  final int? goalMl;

  @override
  List<Object?> get props => [glassMl, goalMl];

  Map<String, Object?> toJson() => _$WaterPreferencesModelToJson(this);
}
