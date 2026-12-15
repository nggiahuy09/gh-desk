import '../../../../../base/gateway/platform/pigeon/battery_api.g.dart';
import '../../domain/entities/battery_charge_state_enum.dart';
import '../../domain/entities/battery_entity.dart';
import '../../domain/entities/battery_health_enum.dart';

extension PlatformBatterySnapshotMapper on PlatformBatterySnapshot {
  // Unplugged, the battery can only drain, whatever status Android last reported (full can linger after unplugging).
  // Plugged in, or with no plug reported, the status decides.
  BatteryChargeState get chargeState => plug == PlatformBatteryPlug.none
      ? BatteryChargeState.discharging
      : switch (status) {
          PlatformBatteryStatus.charging => BatteryChargeState.charging,
          PlatformBatteryStatus.full => BatteryChargeState.full,
          PlatformBatteryStatus.notCharging => BatteryChargeState.notCharging,
          PlatformBatteryStatus.discharging => BatteryChargeState.discharging,
          PlatformBatteryStatus.unknown => BatteryChargeState.unknown,
        };

  BatteryEntity toDomain(DateTime? fullAt) => BatteryEntity(
    chargeState: chargeState,
    health: switch (health) {
      PlatformBatteryHealth.good => BatteryHealth.good,
      PlatformBatteryHealth.overheat => BatteryHealth.overheat,
      PlatformBatteryHealth.cold => BatteryHealth.cold,
      PlatformBatteryHealth.dead => BatteryHealth.dead,
      PlatformBatteryHealth.overVoltage => BatteryHealth.overVoltage,
      PlatformBatteryHealth.failure => BatteryHealth.failure,
      PlatformBatteryHealth.unknown => BatteryHealth.unknown,
    },
    fullAt: fullAt,
    temperatureCelsius: temperatureCelsius,
    level: level,
    isPresent: isPresent,
  );
}
