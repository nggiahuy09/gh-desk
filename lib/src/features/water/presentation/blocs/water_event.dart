part of 'water_bloc.dart';

@immutable
sealed class WaterEvent {
  const WaterEvent();
}

final class _WaterWatchEvent extends WaterEvent {
  const _WaterWatchEvent();
}

final class WaterGlassAddEvent extends WaterEvent {
  const WaterGlassAddEvent(this.ml);

  final int ml;
}

// Handled one at a time, since the goal and glass size are stored together.
sealed class WaterPreferencesChangeEvent extends WaterEvent {
  const WaterPreferencesChangeEvent();
}

// Up or down from the stored goal, so quick taps add up.
final class WaterGoalChangeEvent extends WaterPreferencesChangeEvent {
  const WaterGoalChangeEvent(this.stepMl);

  final int stepMl;
}

final class WaterGlassSizeChangeEvent extends WaterPreferencesChangeEvent {
  const WaterGlassSizeChangeEvent(this.glassSize);

  final WaterGlassSize glassSize;
}

// Carries the glass on screen, so a second tap before the screen follows never takes back another one.
final class WaterGlassUndoEvent extends WaterEvent {
  const WaterGlassUndoEvent(this.logId);

  final int logId;
}
