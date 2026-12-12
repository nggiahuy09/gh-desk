import 'dart:io';

import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/gateway/api/gd_api_client.dart';
import 'package:gh_deck/base/gateway/cache/gd_cache_store.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/weather/data/datasources/local/weather_local_datasrc.dart';
import 'package:gh_deck/src/features/weather/data/datasources/remote/weather_remote_datasrc.dart';
import 'package:gh_deck/src/features/weather/data/repositories/weather_repo_impl.dart';
import 'package:gh_deck/src/features/weather/domain/entities/air_quality_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/current_weather_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_condition_enum.dart';
import 'package:logging/logging.dart';

import '../../../../../helpers/fake_http_adapter.dart';
import '../../../../../helpers/log_capture.dart';

const _fixtures = 'test/src/features/weather/data/datasources/remote/fixtures';

// Central Hà Nội, where the fixtures were fetched.
const _latitude = 21.0285;
const _longitude = 105.8542;

// The fixtures: 20.2 °C, overcast (WMO 3), daytime; US AQI 91.
final String _forecastFixture = File('$_fixtures/forecast_current.json').readAsStringSync();
final String _airQualityFixture = File('$_fixtures/air_quality_current.json').readAsStringSync();
const _laterForecast = '{"current": {"temperature_2m": 18.5, "weather_code": 61, "is_day": 0}}';
const _laterAirQuality = '{"current": {"us_aqi": 42}}';

final _firstFetch = DateTime.utc(2026, 12, 12, 1);
final _offline = FakeHttpAdapter.fail(const SocketException('Failed host lookup: api.open-meteo.com'));

late Dio _dio;
late DateTime _now;

CurrentWeatherEntity _fixtureWeather(DateTime fetchedAt, {required bool isStale}) =>
    CurrentWeatherEntity(condition: WeatherCondition.overcast, fetchedAt: fetchedAt, temperatureCelsius: 20.2, isDay: true, isStale: isStale);

FakeHttpAdapter _answer(String body) {
  final adapter = FakeHttpAdapter.respond(body);
  _dio.httpClientAdapter = adapter;
  return adapter;
}

// The repository stamps a fetch with clock.now(), the cache store with its own clock: both read _now.
Future<Either<GDException, CurrentWeatherEntity>> _getCurrentWeather({double latitude = _latitude, double longitude = _longitude}) =>
    withClock(Clock(() => _now), () => WeatherRepositoryImpl().getCurrentWeather(latitude: latitude, longitude: longitude));

Future<Either<GDException, AirQualityEntity>> _getAirQuality({double latitude = _latitude, double longitude = _longitude}) =>
    withClock(Clock(() => _now), () => WeatherRepositoryImpl().getAirQuality(latitude: latitude, longitude: longitude));

void main() {
  late GDDatabase database;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    _dio = Dio();
    _now = _firstFetch;
    getIt
      ..registerSingleton(WeatherLocalDatasource(GDCacheStore(database.cacheItemsDao, () => _now)))
      ..registerSingleton(WeatherRemoteDatasource(GDApiClient(_dio)));
    addTearDown(() async {
      await getIt.reset();
      await database.close();
    });
  });

  group('getCurrentWeather', () {
    test('with nothing cached it fetches, maps the WMO code and stamps the fetch time', () async {
      _answer(_forecastFixture);

      expect((await _getCurrentWeather()).toNullable(), _fixtureWeather(_firstFetch, isStale: false));
    });

    test('inside the 14-minute TTL the cached value comes back without a network call', () async {
      _answer(_forecastFixture);
      await _getCurrentWeather();
      final adapter = _answer(_laterForecast);
      _now = _firstFetch.add(const Duration(minutes: 13, seconds: 59));

      expect((await _getCurrentWeather()).toNullable(), _fixtureWeather(_firstFetch, isStale: false));
      expect(adapter.requests, isEmpty);
    });

    // Refreshes come on quarter-hour ticks; the fetch stamps its time a moment after the tick that started it.
    test('each quarter-hour tick fetches again, even when the last fetch finished a moment after its tick', () async {
      final tick = DateTime.utc(2026, 12, 12, 1, 45);
      _now = tick.add(const Duration(milliseconds: 500));
      _answer(_forecastFixture);
      await _getCurrentWeather();
      _answer(_airQualityFixture);
      await _getAirQuality();

      final forecastAdapter = _answer(_laterForecast);
      _now = tick.add(const Duration(minutes: 15, milliseconds: 10));
      expect((await _getCurrentWeather()).toNullable()?.temperatureCelsius, 18.5);
      expect(forecastAdapter.requests, hasLength(1));

      final airQualityAdapter = _answer(_laterAirQuality);
      _now = tick.add(const Duration(hours: 1, milliseconds: 10));
      expect((await _getAirQuality()).toNullable()?.usAqi, 42);
      expect(airQualityAdapter.requests, hasLength(1));
    });

    test('from the TTL on it fetches again and caches the new value', () async {
      _answer(_forecastFixture);
      await _getCurrentWeather();
      _answer(_laterForecast);
      final refetchedAt = _firstFetch.add(const Duration(minutes: 14));
      _now = refetchedAt;

      final expected = CurrentWeatherEntity(condition: WeatherCondition.rain, fetchedAt: refetchedAt, temperatureCelsius: 18.5, isDay: false, isStale: false);
      expect((await _getCurrentWeather()).toNullable(), expected);

      final adapter = _answer(_forecastFixture);
      _now = refetchedAt.add(const Duration(minutes: 1));
      expect((await _getCurrentWeather()).toNullable(), expected, reason: 'the new value is the one cached');
      expect(adapter.requests, isEmpty);
    });

    test('offline, the last value is served marked stale with its own fetch time', () async {
      _answer(_forecastFixture);
      await _getCurrentWeather();
      _dio.httpClientAdapter = _offline;
      _now = _firstFetch.add(const Duration(hours: 5));

      expect((await _getCurrentWeather()).toNullable(), _fixtureWeather(_firstFetch, isStale: true));
    });

    test('a server error also falls back to the stale value', () async {
      _answer(_forecastFixture);
      await _getCurrentWeather();
      _dio.httpClientAdapter = FakeHttpAdapter.respond('{"error": true, "reason": "Too many requests"}', statusCode: 429);
      _now = _firstFetch.add(const Duration(hours: 1));

      expect((await _getCurrentWeather()).toNullable(), _fixtureWeather(_firstFetch, isStale: true));
    });

    test('offline with nothing cached, the network failure comes back', () async {
      _dio.httpClientAdapter = _offline;

      expect((await _getCurrentWeather()).getLeft().toNullable(), isA<GDNetworkException>());
    });

    test('a cached value for a place within about 2.5 km is served for this one', () async {
      _answer(_forecastFixture);
      await _getCurrentWeather();
      final adapter = _answer(_laterForecast);

      final nearby = await _getCurrentWeather(latitude: _latitude + 0.024, longitude: _longitude - 0.024);

      expect(nearby.toNullable(), _fixtureWeather(_firstFetch, isStale: false));
      expect(adapter.requests, isEmpty);
    });

    test('offline, a device fix rounded a step or two away still gets the stale value', () async {
      _answer(_forecastFixture);
      await _getCurrentWeather(latitude: 21.03, longitude: 105.85);
      _dio.httpClientAdapter = _offline;
      _now = _firstFetch.add(const Duration(minutes: 90));

      // 105.86 - 105.85 is 0.010000000000001563 in floating point, so each gap here is a little over its step.
      for (final (latitude, longitude) in [(21.03, 105.86), (21.05, 105.83), (21.01, 105.87)]) {
        final result = await _getCurrentWeather(latitude: latitude, longitude: longitude);
        expect(result.toNullable(), _fixtureWeather(_firstFetch, isStale: true), reason: '($latitude, $longitude)');
      }
    });

    test('a fresh cached value for another place is not served: it fetches for the new place', () async {
      _answer(_forecastFixture);
      await _getCurrentWeather();
      final adapter = _answer(_laterForecast);

      final elsewhere = await _getCurrentWeather(latitude: _latitude + 0.03);

      expect(elsewhere.toNullable()?.temperatureCelsius, 18.5);
      expect(adapter.requests.single.uri.queryParameters['latitude'], '${_latitude + 0.03}');
    });

    test('offline, a cached value for another place is not served as stale either', () async {
      _answer(_forecastFixture);
      await _getCurrentWeather();
      _dio.httpClientAdapter = _offline;

      expect((await _getCurrentWeather(longitude: _longitude + 0.03)).getLeft().toNullable(), isA<GDNetworkException>());
    });

    test('either side of the 180th meridian is the same place', () async {
      _answer(_forecastFixture);
      await _getCurrentWeather(latitude: -16.5, longitude: 179.998);
      final adapter = _answer(_laterForecast);

      expect((await _getCurrentWeather(latitude: -16.5, longitude: -179.998)).toNullable(), _fixtureWeather(_firstFetch, isStale: false));
      expect(adapter.requests, isEmpty);
    });

    test('when the cache cannot be written the fetched value still comes back, and the failure is logged', () async {
      final records = captureLogs();
      await database.customStatement("CREATE TRIGGER no_cache BEFORE INSERT ON cache_items BEGIN SELECT RAISE(ABORT, 'disk full'); END");
      _answer(_forecastFixture);

      expect((await _getCurrentWeather()).toNullable(), _fixtureWeather(_firstFetch, isStale: false));
      expect(
        records.where((record) => record.loggerName == 'Weather').map((record) => (record.level, record.message)),
        [(Level.WARNING, 'Caching CachedForecastModel failed (SqliteException)')],
      );
    });
  });

  group('getAirQuality', () {
    test('with nothing cached it fetches and stamps the fetch time', () async {
      _answer(_airQualityFixture);

      expect((await _getAirQuality()).toNullable(), AirQualityEntity(_firstFetch, 91, isStale: false));
    });

    test('the cached value lasts 59 minutes, then it fetches again', () async {
      _answer(_airQualityFixture);
      await _getAirQuality();

      final adapter = _answer(_laterAirQuality);
      _now = _firstFetch.add(const Duration(minutes: 58, seconds: 59));
      expect((await _getAirQuality()).toNullable(), AirQualityEntity(_firstFetch, 91, isStale: false));
      expect(adapter.requests, isEmpty);

      final refetchedAt = _firstFetch.add(const Duration(minutes: 59));
      _now = refetchedAt;
      expect((await _getAirQuality()).toNullable(), AirQualityEntity(refetchedAt, 42, isStale: false));
    });

    test('offline, the last value is served marked stale; with nothing for this place the failure comes back', () async {
      _answer(_airQualityFixture);
      await _getAirQuality();
      _dio.httpClientAdapter = _offline;
      _now = _firstFetch.add(const Duration(hours: 3));

      expect((await _getAirQuality()).toNullable(), AirQualityEntity(_firstFetch, 91, isStale: true));
      expect((await _getAirQuality(latitude: _latitude - 0.03)).getLeft().toNullable(), isA<GDNetworkException>());
    });

    test('weather and air quality are cached apart', () async {
      _answer(_airQualityFixture);
      await _getAirQuality();
      _dio.httpClientAdapter = _offline;

      expect((await _getCurrentWeather()).getLeft().toNullable(), isA<GDNetworkException>());
    });
  });
}
