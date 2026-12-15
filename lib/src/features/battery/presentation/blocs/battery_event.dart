part of 'battery_bloc.dart';

@immutable
sealed class BatteryEvent {
  const BatteryEvent();
}

final class _BatteryWatchEvent extends BatteryEvent {
  const _BatteryWatchEvent();
}
