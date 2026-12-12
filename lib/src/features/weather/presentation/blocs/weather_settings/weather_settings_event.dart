part of 'weather_settings_bloc.dart';

@immutable
sealed class WeatherSettingsEvent {
  const WeatherSettingsEvent();
}

final class _WeatherSettingsWatchEvent extends WeatherSettingsEvent {
  const _WeatherSettingsWatchEvent();
}

// Carries both choices, the one changed and the one kept, since they are saved together.
final class WeatherSettingsChangeEvent extends WeatherSettingsEvent {
  const WeatherSettingsChangeEvent({required this.refreshInterval, required this.unit});

  final WeatherRefreshInterval refreshInterval;
  final WeatherTemperatureUnit unit;
}
