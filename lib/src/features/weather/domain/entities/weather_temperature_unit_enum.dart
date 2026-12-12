import '../../../../../l10n/gd_strings.dart';

// The unit the temperature is shown in; it is always fetched and cached in Celsius.
enum WeatherTemperatureUnit {
  celsius(_celsiusLabel),
  fahrenheit(_fahrenheitLabel);

  const WeatherTemperatureUnit(this.label);

  final String Function(GDLocalizations strings) label;

  // Celsius until the user picks another unit; a value the app does not know reads as Celsius.
  static WeatherTemperatureUnit fromStored(String? value) => switch (value) {
    'fahrenheit' => fahrenheit,
    _ => celsius,
  };

  String toStored() => switch (this) {
    WeatherTemperatureUnit.celsius => 'celsius',
    WeatherTemperatureUnit.fahrenheit => 'fahrenheit',
  };

  double fromCelsius(double degreesCelsius) => switch (this) {
    WeatherTemperatureUnit.celsius => degreesCelsius,
    WeatherTemperatureUnit.fahrenheit => degreesCelsius * 9.0 / 5.0 + 32.0,
  };
}

String _celsiusLabel(GDLocalizations strings) => strings.settingsWeatherCelsiusLabel;

String _fahrenheitLabel(GDLocalizations strings) => strings.settingsWeatherFahrenheitLabel;
