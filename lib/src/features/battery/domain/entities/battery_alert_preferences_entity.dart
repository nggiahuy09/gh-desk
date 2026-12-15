import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'battery_charge_limit_enum.dart';
import 'battery_hot_threshold_enum.dart';

// The user's choices in Settings › Battery; the defaults until the first change.
@immutable
final class BatteryAlertPreferencesEntity with Equatable {
  const BatteryAlertPreferencesEntity({
    this.chargeLimit = BatteryChargeLimit.percent100,
    this.hotThreshold = BatteryHotThreshold.celsius40,
    this.isChargedAlertOn = true,
    this.isHotAlertOn = true,
  });

  final BatteryChargeLimit chargeLimit;
  final BatteryHotThreshold hotThreshold;
  final bool isChargedAlertOn;
  final bool isHotAlertOn;

  @override
  List<Object?> get props => [chargeLimit, hotThreshold, isChargedAlertOn, isHotAlertOn];
}
