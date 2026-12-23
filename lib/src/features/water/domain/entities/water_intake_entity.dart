import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'water_preferences_entity.dart';

// The water drunk in one local day, against that day's goal.
@immutable
final class WaterIntakeEntity with Equatable {
  const WaterIntakeEntity(this.preferences, this.totalMl, {this.latestLog});

  // The glass an undo takes back; null while nothing is logged that day.
  final WaterLogEntity? latestLog;
  final WaterPreferencesEntity preferences;
  final int totalMl;

  // Rounded up, so that many glasses always reach the goal.
  int get glassGoal => (preferences.goalMl / preferences.glassSize.ml).ceil();

  // Whole glasses of the chosen size, whatever sizes were logged.
  int get glasses => totalMl ~/ preferences.glassSize.ml;

  // 0.0–1.0; stays full past the goal.
  double get progress => (totalMl / preferences.goalMl).clamp(0.0, 1.0);

  int get remainingMl => math.max(preferences.goalMl - totalMl, 0);

  @override
  List<Object?> get props => [latestLog, preferences, totalMl];
}

@immutable
final class WaterLogEntity with Equatable {
  const WaterLogEntity({required this.at, required this.id, required this.ml});

  final DateTime at;
  final int id;
  final int ml;

  @override
  List<Object?> get props => [at, id, ml];
}
