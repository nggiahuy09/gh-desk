part of 'battery_bloc.dart';

@immutable
sealed class BatteryState with Equatable {
  const BatteryState();

  @override
  List<Object?> get props => [];
}

// Before the first read has come back.
final class BatteryLoadingState extends BatteryState {
  const BatteryLoadingState();
}

final class BatteryLoadedState extends BatteryState {
  const BatteryLoadedState({required this.battery});

  final BatteryEntity battery;

  @override
  List<Object?> get props => [...super.props, battery];
}

final class BatteryUnavailableState extends BatteryState {
  const BatteryUnavailableState();
}
