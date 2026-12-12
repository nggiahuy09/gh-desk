// The sky now, grouped from the WMO weather code Open-Meteo sends (intensity is dropped: the panel shows one word).
enum WeatherCondition {
  clear,
  mainlyClear,
  partlyCloudy,
  overcast,
  fog,
  drizzle,
  rain,
  freezingRain,
  rainShowers,
  snow,
  snowShowers,
  thunderstorm,
  unknown;

  // A code outside Open-Meteo's WMO table reads as unknown, so a new code never fails the panel.
  static WeatherCondition fromRemote(int code) => switch (code) {
    0 => clear,
    1 => mainlyClear,
    2 => partlyCloudy,
    3 => overcast,
    45 || 48 => fog,
    51 || 53 || 55 => drizzle,
    61 || 63 || 65 => rain,
    56 || 57 || 66 || 67 => freezingRain,
    80 || 81 || 82 => rainShowers,
    71 || 73 || 75 || 77 => snow,
    85 || 86 => snowShowers,
    95 || 96 || 99 => thunderstorm,
    _ => unknown,
  };
}
