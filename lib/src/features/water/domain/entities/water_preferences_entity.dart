import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

@immutable
final class WaterPreferencesEntity with Equatable {
  const WaterPreferencesEntity({this.glassSize = WaterGlassSize.ml250, this.goalMl = defaultGoalMl}) : assert(goalMl > 0, 'The daily goal must be above 0 ml');

  static const defaultGoalMl = 2000;
  static const maxGoalMl = 5000;
  static const minGoalMl = 500;
  // One tap in Settings.
  static const goalStepMl = 100;

  final WaterGlassSize glassSize;
  final int goalMl;

  @override
  List<Object?> get props => [glassSize, goalMl];

  WaterPreferencesEntity withGlassSize(WaterGlassSize glassSize) => WaterPreferencesEntity(glassSize: glassSize, goalMl: goalMl);

  // Kept between the lowest and highest goal.
  WaterPreferencesEntity withGoalChangedBy(int ml) => WaterPreferencesEntity(glassSize: glassSize, goalMl: (goalMl + ml).clamp(minGoalMl, maxGoalMl));
}

// The glass the user drinks from; it also sets how many glasses make the daily goal.
enum WaterGlassSize {
  ml150(150),
  ml250(250),
  ml500(500);

  const WaterGlassSize(this.ml);

  final int ml;

  // 250 ml until the user picks another; a value the app does not offer reads as that default.
  static WaterGlassSize fromStored(int? ml) => values.firstWhere((size) => size.ml == ml, orElse: () => ml250);

  int toStored() => ml;
}
