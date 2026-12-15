part of 'battery_settings_bloc.dart';

@immutable
sealed class BatterySettingsEvent {
  const BatterySettingsEvent();
}

final class _BatterySettingsWatchEvent extends BatterySettingsEvent {
  const _BatterySettingsWatchEvent();
}

// Carries every choice, the one changed and those kept, since they are saved together.
final class BatterySettingsChangeEvent extends BatterySettingsEvent {
  const BatterySettingsChangeEvent({required this.chargeLimit, required this.hotThreshold, required this.isChargedAlertOn, required this.isHotAlertOn});

  final BatteryChargeLimit chargeLimit;
  final BatteryHotThreshold hotThreshold;
  final bool isChargedAlertOn;
  final bool isHotAlertOn;
}
