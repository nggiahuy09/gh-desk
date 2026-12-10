part of 'clock_bloc.dart';

@immutable
sealed class ClockEvent {
  const ClockEvent();
}

final class _ClockWatchEvent extends ClockEvent {
  const _ClockWatchEvent(this.precision);

  final ClockPrecision precision;
}
