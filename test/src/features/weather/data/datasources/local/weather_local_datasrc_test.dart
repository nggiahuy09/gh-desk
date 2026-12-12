import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/cache/gd_cache_store.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/src/features/weather/data/datasources/local/models/cached_weather_model.dart';
import 'package:gh_deck/src/features/weather/data/datasources/local/weather_local_datasrc.dart';
import 'package:gh_deck/src/features/weather/data/datasources/remote/models/air_quality_model.dart';
import 'package:gh_deck/src/features/weather/data/datasources/remote/models/weather_forecast_model.dart';

const _ttl = Duration(minutes: 15);

const _forecast = CachedForecastModel(forecast: WeatherForecastModel(WeatherCurrentModel(20.2, 3, isDay: false)), latitude: 21.0285, longitude: 105.8542);
const _airQuality = CachedAirQualityModel(airQuality: AirQualityModel(AirQualityCurrentModel(91)), latitude: 21.0285, longitude: 105.8542);

final _fetchedAt = DateTime.utc(2026, 12, 12, 1);

void main() {
  late GDDatabase database;
  late WeatherLocalDatasource datasource;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    datasource = WeatherLocalDatasource(GDCacheStore(database.cacheItemsDao, () => _fetchedAt));
    addTearDown(database.close);
  });

  test('nothing is cached at first', () async {
    expect(await datasource.readForecast(), isNull);
    expect(await datasource.readAirQuality(), isNull);
  });

  test('a forecast reads back with its place, under a key that holds no location', () async {
    await datasource.writeForecast(_forecast, _ttl);

    expect(await datasource.readForecast(), GDCacheEntry(_forecast, _fetchedAt, isStale: false));
    expect((await database.cacheItemsDao.find('weather.forecast'))?.ttl, _ttl);
  });

  test('air quality reads back with its place, under its own key', () async {
    await datasource.writeAirQuality(_airQuality, _ttl);

    expect(await datasource.readAirQuality(), GDCacheEntry(_airQuality, _fetchedAt, isStale: false));
    expect(await database.cacheItemsDao.find('weather.airQuality'), isNotNull);
    expect(await datasource.readForecast(), isNull);
  });

  test('an entry in another shape reads as nothing and is dropped', () async {
    await database.cacheItemsDao.write(key: 'weather.forecast', json: {'temperature': 20.2}, fetchedAt: _fetchedAt, ttl: _ttl);
    await database.cacheItemsDao.write(key: 'weather.airQuality', json: [91], fetchedAt: _fetchedAt, ttl: _ttl);

    expect(await datasource.readForecast(), isNull);
    expect(await datasource.readAirQuality(), isNull);
    expect(await database.cacheItemsDao.find('weather.forecast'), isNull);
  });
}
