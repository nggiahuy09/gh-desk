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

// Carries the glass on screen, so a second tap before the screen follows never takes back another one.
final class WaterGlassUndoEvent extends WaterEvent {
  const WaterGlassUndoEvent(this.logId);

  final int logId;
}
