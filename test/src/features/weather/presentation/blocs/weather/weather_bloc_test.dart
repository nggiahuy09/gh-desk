import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/gateway/api/gd_api_client.dart';
import 'package:gh_deck/base/gateway/cache/gd_cache_store.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/clock/domain/repositories/clock_repo.dart';
import 'package:gh_deck/src/features/weather/data/datasources/local/weather_local_datasrc.dart';
import 'package:gh_deck/src/features/weather/data/datasources/local/weather_settings_local_datasrc.dart';
import 'package:gh_deck/src/features/weather/data/datasources/remote/weather_remote_datasrc.dart';
import 'package:gh_deck/src/features/weather/data/repositories/weather_repo_impl.dart';
import 'package:gh_deck/src/features/weather/domain/entities/air_quality_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/current_weather_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_condition_enum.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_preferences_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_temperature_unit_enum.dart';
import 'package:gh_deck/src/features/weather/domain/repositories/weather_repo.dart';
import 'package:gh_deck/src/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:gh_deck/src/shared/location/data/datasources/local/location_local_datasrc.dart';
import 'package:gh_deck/src/shared/location/data/datasources/location_platform_datasrc.dart';
import 'package:gh_deck/src/shared/location/data/repositories/location_repo_impl.dart';
import 'package:gh_deck/src/shared/location/domain/entities/location_entity.dart';
import 'package:gh_deck/src/shared/location/domain/repositories/location_repo.dart';
import 'package:logging/logging.dart';

import '../../../../../../helpers/fake_clock_repo.dart';
import '../../../../../../helpers/fake_geolocator.dart';
import '../../../../../../helpers/fake_weather_repo.dart';
import '../../../../../../helpers/log_capture.dart';

final _cause = StateError('cause');

final CurrentWeatherEntity _staleWeather = CurrentWeatherEntity(
  condition: WeatherCondition.rain,
  fetchedAt: DateTime(2026, 12, 8, 7, 12),
  temperatureCelsius: 18.4,
  isDay: false,
  isStale: true,
);

// Each failure the repositories can return, by the reason the row shows for it.
final Map<GDException, WeatherErrorReason> _reasonByFailure = {
  GDLocationPermissionException(_cause, StackTrace.empty): WeatherErrorReason.locationPermission,
  GDLocationServiceException(_cause, StackTrace.empty): WeatherErrorReason.locationOff,
  GDLocationUnavailableException(_cause, StackTrace.empty): WeatherErrorReason.locationUnavailable,
  GDNetworkException(_cause, StackTrace.empty): WeatherErrorReason.offline,
  GDServerException(_cause, StackTrace.empty): WeatherErrorReason.unavailable,
  GDUnknownException(_cause, StackTrace.empty): WeatherErrorReason.unavailable,
};

Iterable<(Level, String)> _weatherLogs(List<LogRecord> records) => records.where((record) => record.loggerName == 'Weather').map((record) => (record.level, record.message));

// Opens the bloc and lets its first refresh finish.
Future<WeatherBloc> _openBloc() async {
  final bloc = WeatherBloc();
  addTearDown(bloc.close);
  await pumpEventQueue();
  return bloc;
}

void main() {
  late FakeClockRepository clock;
  late FakeLocationRepository location;
  late FakeWeatherRepository weather;

  setUp(() {
    clock = FakeClockRepository();
    location = FakeLocationRepository();
    weather = FakeWeatherRepository();
    registerClockRepository(clock);
    registerWeatherRepositories(location: location, weather: weather);
  });

  test('starts loading, then shows the weather and air quality where the location is', () async {
    final bloc = WeatherBloc();
    addTearDown(bloc.close);
    expect(bloc.state, const WeatherLoadingState());

    await pumpEventQueue();

    expect(bloc.state, WeatherLoadedState(airQuality: designAirQuality, location: designLocation, weather: designWeather));
    expect(weather.places, [(21.03, 105.85)]);
  });

  // Drift runs a failed query again each time a paused listener resumes, which once made this loop until memory ran out.
  test('a database that cannot be opened shows an error once, not in a loop', () async {
    final records = captureLogs();
    await getIt.reset();
    final database = GDDatabase(NativeDatabase.memory(setup: (_) => throw StateError('cannot open')));
    addTearDown(database.close);
    getIt
      ..registerSingleton<ClockRepository>(clock)
      ..registerSingleton(LocationLocalDatasource(database.settingsDao))
      ..registerSingleton(LocationPlatformDatasource(FakeGeolocator()))
      ..registerSingleton<LocationRepository>(LocationRepositoryImpl())
      ..registerSingleton(WeatherLocalDatasource(GDCacheStore(database.cacheItemsDao, () => designNow)))
      ..registerSingleton(WeatherSettingsLocalDatasource(database.settingsDao))
      ..registerSingleton(WeatherRemoteDatasource(GDApiClient.create()))
      ..registerSingleton<WeatherRepository>(WeatherRepositoryImpl());

    final bloc = await _openBloc();
    await pumpEventQueue(times: 200);

    expect(bloc.state, const WeatherLoadErrorState(reason: WeatherErrorReason.unavailable));
    expect(_weatherLogs(records).where((log) => log.$1 == Level.SEVERE), hasLength(1));
  });

  test('failed air quality only leaves the AQI out, and is not logged', () async {
    final records = captureLogs();
    weather.answerAirQuality(Left(GDNetworkException(_cause, StackTrace.empty)));

    final bloc = await _openBloc();

    expect(bloc.state, WeatherLoadedState(location: designLocation, weather: designWeather));
    expect(_weatherLogs(records), isEmpty);
  });

  test('a location failure shows its reason and fetches no weather', () async {
    for (final MapEntry(key: failure, value: reason) in _reasonByFailure.entries.take(3)) {
      location.answer(Left(failure));

      final bloc = await _openBloc();

      expect(bloc.state, WeatherLoadErrorState(reason: reason), reason: '${failure.runtimeType}');
    }
    expect(weather.places, isEmpty);
  });

  test('a weather failure shows its reason', () async {
    for (final MapEntry(key: failure, value: reason) in _reasonByFailure.entries.skip(3)) {
      weather.answerWeather(Left(failure));

      final bloc = await _openBloc();

      expect(bloc.state, WeatherLoadErrorState(reason: reason), reason: '${failure.runtimeType}');
    }
  });

  test('expected failures are logged as warnings, an unknown one as severe', () async {
    final records = captureLogs();
    location.answer(Left(GDLocationPermissionException(_cause, StackTrace.empty)));
    await _openBloc();
    location.answer(const Right(designLocation));
    weather.answerWeather(Left(GDUnknownException(_cause, StackTrace.empty)));
    await _openBloc();

    expect(_weatherLogs(records), [
      (Level.WARNING, 'Weather refresh failed (GDLocationPermissionException)'),
      (Level.SEVERE, 'Weather refresh failed (GDUnknownException)'),
    ]);
  });

  test('each tick refreshes, so a picked city or a stale answer shows on the next one', () async {
    const daNang = CityLocationEntity(latitude: 16.07, longitude: 108.22, name: 'Đà Nẵng');
    final bloc = await _openBloc();
    location.answer(const Right(daNang));
    weather
      ..answerWeather(Right(_staleWeather))
      ..answerAirQuality(Right(AirQualityEntity(DateTime(2026, 12, 8, 7), 42, isStale: true)));

    clock.tick(DateTime(2026, 12, 8, 9, 45));
    await pumpEventQueue();

    expect(bloc.state, WeatherLoadedState(airQuality: AirQualityEntity(DateTime(2026, 12, 8, 7), 42, isStale: true), location: daNang, weather: _staleWeather));
    expect(weather.places, [(21.03, 105.85), (16.07, 108.22)]);
  });

  test('a stale value is logged once, however many refreshes serve it again', () async {
    final records = captureLogs();
    weather.answerWeather(Right(_staleWeather));
    await _openBloc();

    clock.tick(DateTime(2026, 12, 8, 9, 45));
    await pumpEventQueue();

    expect(_weatherLogs(records), [(Level.WARNING, 'Showing the weather fetched at 2026-12-08T07:12:00.000: the refresh failed')]);
  });

  test('a failed tick keeps the row as it is and is logged', () async {
    final records = captureLogs();
    final bloc = await _openBloc();
    weather.answerWeather(Right(_staleWeather));

    clock.emitFailure(GDUnknownException(_cause, StackTrace.empty));
    await pumpEventQueue();

    expect(bloc.state, WeatherLoadedState(airQuality: designAirQuality, location: designLocation, weather: designWeather));
    expect(_weatherLogs(records), [(Level.WARNING, 'Weather refresh tick failed')]);
    expect(weather.places, hasLength(1));
  });

  test('a unit picked in Settings comes with the next weather, refreshed at once', () async {
    final bloc = await _openBloc();

    await weather.savePreferences(const WeatherPreferencesEntity(unit: WeatherTemperatureUnit.fahrenheit));
    await pumpEventQueue();

    expect(bloc.state, WeatherLoadedState(airQuality: designAirQuality, location: designLocation, weather: designWeather, unit: WeatherTemperatureUnit.fahrenheit));
    expect(weather.places, hasLength(2));
  });

  test('a city picked in Settings shows at once, without waiting for the next tick', () async {
    const daNang = CityLocationEntity(latitude: 16.07, longitude: 108.22, name: 'Đà Nẵng');
    final bloc = await _openBloc();

    await location.saveCity(daNang);
    await pumpEventQueue();

    expect(bloc.state, WeatherLoadedState(airQuality: designAirQuality, location: daNang, weather: designWeather));
    expect(weather.places.last, (16.07, 108.22));
  });

  test('unreadable preferences fall back to Celsius and are logged', () async {
    final records = captureLogs();
    final bloc = await _openBloc();

    weather.emitPreferencesFailure(GDUnknownException(_cause, StackTrace.empty));
    await pumpEventQueue();

    expect((bloc.state as WeatherLoadedState).unit, WeatherTemperatureUnit.celsius);
    expect(_weatherLogs(records), contains((Level.WARNING, 'Weather preferences failed to load')));
  });
}
