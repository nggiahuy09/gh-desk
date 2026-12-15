part of 'battery_alert_bloc.dart';

@immutable
sealed class BatteryAlertState with Equatable {
  const BatteryAlertState();

  @override
  List<Object?> get props => [];
}

// The module is off, blocked or missing the notification permission: nothing is watched.
final class BatteryAlertIdleState extends BatteryAlertState {
  const BatteryAlertIdleState();
}

// The module is active: every battery reading is checked against Settings › Battery.
final class BatteryAlertWatchingState extends BatteryAlertState {
  const BatteryAlertWatchingState();
}
