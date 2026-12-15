// The level from which a charged alert fires while plugged in; 80% suits a phone that stays on the charger.
enum BatteryChargeLimit {
  percent80(80),
  percent90(90),
  percent100(100);

  const BatteryChargeLimit(this.percent);

  final int percent;

  // Full until the user picks another; a value the app does not offer reads as that default.
  static BatteryChargeLimit fromStored(int? percent) => values.firstWhere((limit) => limit.percent == percent, orElse: () => percent100);

  int toStored() => percent;
}
