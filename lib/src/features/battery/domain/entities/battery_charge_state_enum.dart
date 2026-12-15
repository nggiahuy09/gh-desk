// Where the battery is heading, from Android's charge status and whether a charger is plugged in.
enum BatteryChargeState {
  charging,
  // Plugged in and full.
  full,
  // Plugged in but held, for example by an 80% charge limit.
  notCharging,
  discharging,
  unknown;

  bool get isCharging => this == BatteryChargeState.charging;

  bool get isPluggedIn => switch (this) {
    BatteryChargeState.charging || BatteryChargeState.full || BatteryChargeState.notCharging => true,
    BatteryChargeState.discharging || BatteryChargeState.unknown => false,
  };
}
