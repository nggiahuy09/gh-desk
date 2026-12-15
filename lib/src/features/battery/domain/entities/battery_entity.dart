import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'battery_charge_state_enum.dart';
import 'battery_health_enum.dart';

@immutable
final class BatteryEntity with Equatable {
  const BatteryEntity({required this.chargeState, required this.health, required this.fullAt, required this.temperatureCelsius, required this.level, required this.isPresent});

  final BatteryChargeState chargeState;
  final BatteryHealth health;
  // Estimated local time the battery is full, to the minute; null unless charging with an estimate.
  final DateTime? fullAt;
  final double? temperatureCelsius;
  // Percent 0–100.
  final int? level;
  // False on a device with no battery (TV box, some emulators): the other values then mean nothing.
  final bool isPresent;

  @override
  List<Object?> get props => [chargeState, health, fullAt, temperatureCelsius, level, isPresent];
}
