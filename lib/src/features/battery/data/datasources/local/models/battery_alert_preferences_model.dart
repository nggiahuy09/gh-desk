import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battery_alert_preferences_model.g.dart';

// Settings › Battery as stored under battery.alerts; a missing value means the default.
@immutable
@JsonSerializable()
final class BatteryAlertPreferencesModel with Equatable {
  const BatteryAlertPreferencesModel({this.chargeLimitPercent, this.hotThresholdCelsius, this.isChargedAlertOn, this.isHotAlertOn});

  factory BatteryAlertPreferencesModel.fromJson(Map<String, Object?> json) => _$BatteryAlertPreferencesModelFromJson(json);

  final int? chargeLimitPercent;
  final int? hotThresholdCelsius;
  final bool? isChargedAlertOn;
  final bool? isHotAlertOn;

  @override
  List<Object?> get props => [chargeLimitPercent, hotThresholdCelsius, isChargedAlertOn, isHotAlertOn];

  Map<String, Object?> toJson() => _$BatteryAlertPreferencesModelToJson(this);
}
