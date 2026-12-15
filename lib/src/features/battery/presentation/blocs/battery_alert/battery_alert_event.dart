part of 'battery_alert_bloc.dart';

@immutable
sealed class BatteryAlertEvent {
  const BatteryAlertEvent();
}

final class _BatteryAlertWatchModuleEvent extends BatteryAlertEvent {
  const _BatteryAlertWatchModuleEvent();
}

final class _BatteryAlertModuleChangedEvent extends BatteryAlertEvent {
  const _BatteryAlertModuleChangedEvent({required this.isActive});

  final bool isActive;
}
