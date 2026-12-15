// The temperature from which a hot battery alert fires; Settings › Battery offers these.
enum BatteryHotThreshold {
  celsius38(38),
  celsius40(40),
  celsius42(42),
  celsius45(45);

  const BatteryHotThreshold(this.celsius);

  final int celsius;

  // 40 °C, the blueprint's alert line, until the user picks another; a value the app does not offer reads as that default.
  static BatteryHotThreshold fromStored(int? celsius) => values.firstWhere((threshold) => threshold.celsius == celsius, orElse: () => celsius40);

  int toStored() => celsius;
}
