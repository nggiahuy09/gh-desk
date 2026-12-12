// How often the clock ticks: every quarter hour (for refreshes), every whole minute or every whole second.
enum ClockPrecision {
  quarterHour(Duration(minutes: 15)),
  minute(Duration(minutes: 1)),
  second(Duration(seconds: 1));

  const ClockPrecision(this.interval);

  final Duration interval;
}
