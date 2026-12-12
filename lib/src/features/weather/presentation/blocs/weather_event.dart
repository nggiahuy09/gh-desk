part of 'weather_bloc.dart';

@immutable
sealed class WeatherEvent {
  const WeatherEvent();
}

final class _WeatherWatchEvent extends WeatherEvent {
  const _WeatherWatchEvent();
}
