// How often Home fetches the weather again; the forecast cache lasts a minute less so each refresh tick finds it expired.
enum WeatherRefreshInterval {
  quarterHour(Duration(minutes: 15)),
  halfHour(Duration(minutes: 30)),
  hour(Duration(hours: 1));

  const WeatherRefreshInterval(this.duration);

  final Duration duration;

  // Every quarter hour until the user picks another interval; a value the app does not offer reads as that default.
  static WeatherRefreshInterval fromStored(int? minutes) => values.firstWhere((interval) => interval.duration.inMinutes == minutes, orElse: () => quarterHour);

  int toStored() => duration.inMinutes;
}
