// How often the clock ticks: on every whole minute or every whole second.
enum ClockPrecision {
  minute(Duration(minutes: 1)),
  second(Duration(seconds: 1));

  const ClockPrecision(this.interval);

  final Duration interval;
}
