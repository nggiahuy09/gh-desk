part of 'weather_settings_bloc.dart';

// Every state carries what the section shows: the defaults and the phone's position until the first read.
@immutable
sealed class WeatherSettingsState with Equatable {
  const WeatherSettingsState({required this.preferences, this.city});

  // Null while the phone's position is used.
  final CityLocationEntity? city;
  final WeatherPreferencesEntity preferences;

  @override
  List<Object?> get props => [city, preferences];
}

final class WeatherSettingsLoadingState extends WeatherSettingsState {
  const WeatherSettingsLoadingState() : super(preferences: const WeatherPreferencesEntity());
}

final class WeatherSettingsLoadedState extends WeatherSettingsState {
  const WeatherSettingsLoadedState({required super.preferences, super.city});
}

final class WeatherSettingsLoadErrorState extends WeatherSettingsState {
  const WeatherSettingsLoadErrorState({required super.preferences, super.city});
}

final class WeatherSettingsSavingState extends WeatherSettingsState {
  const WeatherSettingsSavingState({required super.preferences, super.city});
}

// What was shown stays; the view shows a brief error.
final class WeatherSettingsSaveErrorState extends WeatherSettingsState {
  const WeatherSettingsSaveErrorState({required super.preferences, super.city});
}
