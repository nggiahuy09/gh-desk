import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_preferences_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_refresh_interval_enum.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_temperature_unit_enum.dart';
import 'package:gh_deck/src/features/weather/presentation/blocs/weather_settings/weather_settings_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../../helpers/fake_weather_repo.dart';
import '../../../../../../helpers/log_capture.dart';

final _failure = GDUnknownException(StateError('disk full'), StackTrace.empty);

Future<WeatherSettingsBloc> _openBloc() async {
  final bloc = WeatherSettingsBloc();
  addTearDown(bloc.close);
  await pumpEventQueue();
  return bloc;
}

void main() {
  late FakeLocationRepository location;
  late FakeWeatherRepository weather;

  setUp(() {
    location = FakeLocationRepository();
    weather = FakeWeatherRepository();
    registerWeatherRepositories(location: location, weather: weather);
  });

  test('starts with the defaults, then shows the stored preferences and the picked city', () async {
    final bloc = WeatherSettingsBloc();
    addTearDown(bloc.close);
    expect(bloc.state, const WeatherSettingsLoadingState());

    await pumpEventQueue();

    expect(bloc.state, const WeatherSettingsLoadedState(preferences: WeatherPreferencesEntity(), city: designLocation));
  });

  test('going back to the phone position shows no city', () async {
    final bloc = await _openBloc();

    await location.useDeviceLocation();
    await pumpEventQueue();

    expect(bloc.state, const WeatherSettingsLoadedState(preferences: WeatherPreferencesEntity()));
  });

  test('a change saves both choices together and shows them', () async {
    final bloc = await _openBloc();
    const fahrenheit = WeatherPreferencesEntity(unit: WeatherTemperatureUnit.fahrenheit);

    bloc.add(const WeatherSettingsChangeEvent(refreshInterval: WeatherRefreshInterval.quarterHour, unit: WeatherTemperatureUnit.fahrenheit));
    await pumpEventQueue();

    expect(weather.savedPreferences, [fahrenheit]);
    expect(bloc.state, const WeatherSettingsLoadedState(preferences: fahrenheit, city: designLocation));
  });

  test('a failed save reaches the view each time, keeps what was shown and is logged', () async {
    final records = captureLogs();
    weather.answerSave(Left(_failure));
    final bloc = await _openBloc();
    final states = <WeatherSettingsState>[];
    final subscription = bloc.stream.listen(states.add);
    addTearDown(subscription.cancel);

    for (var attempt = 0; attempt < 2; attempt++) {
      bloc.add(const WeatherSettingsChangeEvent(refreshInterval: WeatherRefreshInterval.hour, unit: WeatherTemperatureUnit.celsius));
      await pumpEventQueue();
    }

    const shown = WeatherPreferencesEntity();
    expect(states, const [
      WeatherSettingsSavingState(preferences: shown, city: designLocation),
      WeatherSettingsSaveErrorState(preferences: shown, city: designLocation),
      WeatherSettingsSavingState(preferences: shown, city: designLocation),
      WeatherSettingsSaveErrorState(preferences: shown, city: designLocation),
    ]);
    expect(records.where((record) => record.level == Level.SEVERE).map((record) => record.message), ['Saving weather settings failed', 'Saving weather settings failed']);
  });

  test('a failed read keeps what was shown and is logged', () async {
    final records = captureLogs();
    final bloc = await _openBloc();

    weather.emitPreferencesFailure(_failure);
    await pumpEventQueue();

    expect(bloc.state, const WeatherSettingsLoadErrorState(preferences: WeatherPreferencesEntity(), city: designLocation));
    expect(records.map((record) => record.message), contains('Weather settings failed to load'));
  });
}
