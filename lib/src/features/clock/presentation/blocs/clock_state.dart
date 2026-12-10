part of 'clock_bloc.dart';

@immutable
sealed class ClockState with Equatable {
  const ClockState();

  @override
  List<Object?> get props => [];
}

// Before the first tick, which follows within a frame.
final class ClockLoadingState extends ClockState {
  const ClockLoadingState();
}

final class ClockTickedState extends ClockState {
  const ClockTickedState({required this.now});

  // Local time, cut down to the bloc's precision.
  final DateTime now;

  @override
  List<Object?> get props => [...super.props, now];
}

final class ClockTickErrorState extends ClockState {
  const ClockTickErrorState();
}
