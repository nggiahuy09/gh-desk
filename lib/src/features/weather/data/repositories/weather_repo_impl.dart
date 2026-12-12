import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:fpdart/fpdart.dart';
import 'package:logging/logging.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../base/gateway/cache/gd_cache_store.dart';
import '../../../../../di/di.dart';
import '../../domain/entities/air_quality_entity.dart';
import '../../domain/entities/current_weather_entity.dart';
import '../../domain/entities/weather_city_entity.dart';
import '../../domain/entities/weather_preferences_entity.dart';
import '../../domain/repositories/weather_repo.dart';
import '../../domain/usecases/search_cities_uc.dart';
import '../datasources/local/models/cached_weather_model.dart';
import '../datasources/local/weather_local_datasrc.dart';
import '../datasources/local/weather_settings_local_datasrc.dart';
import '../datasources/remote/weather_remote_datasrc.dart';
import 'weather_repo_mapper.dart';

final class WeatherRepositoryImpl extends WeatherRepository with GDRepository {
  final WeatherLocalDatasource _local = getIt.get<WeatherLocalDatasource>();
  final WeatherRemoteDatasource _remote = getIt.get<WeatherRemoteDatasource>();
  final WeatherSettingsLocalDatasource _settings = getIt.get<WeatherSettingsLocalDatasource>();

  // Both coordinates within the tolerance; across the 180th meridian 179.999 and -179.999 are neighbours.
  static bool _isSamePlace({required double cachedLatitude, required double cachedLongitude, required double latitude, required double longitude}) {
    final longitudeGap = (cachedLongitude - longitude).abs() % 360.0;
    return (cachedLatitude - latitude).abs() <= _samePlaceDegrees && math.min(longitudeGap, 360.0 - longitudeGap) <= _samePlaceDegrees;
  }

  // Open-Meteo refreshes the US AQI every hour, the forecast as often as the user's refresh interval asks. A minute short of
  // each, because refreshes come on quarter-hour ticks and an entry stamped just after one tick must have expired by the matching later one.
  static const _airQualityTtl = Duration(minutes: 59);
  static const _refreshSlack = Duration(minutes: 1);
  // About 2.5 km: two or three 0.01° steps of a rounded device fix (Android's approximate grid is about 2 km) keep the cache,
  // another city does not. Not a multiple of 0.01, so a float gap like 0.010000000000001563 never falls just outside it.
  static const _samePlaceDegrees = 0.025;

  static final _log = Logger('Weather');

  @override
  Future<Either<GDException, AirQualityEntity>> getAirQuality({required double latitude, required double longitude}) => guard(() async {
    final cached = await _local.readAirQuality();
    final cachedHere = cached != null && _isSamePlace(cachedLatitude: cached.value.latitude, cachedLongitude: cached.value.longitude, latitude: latitude, longitude: longitude)
        ? cached
        : null;
    final entry = await _cachedOrFetched(
      cached: cachedHere,
      ttl: _airQualityTtl,
      fetch: () async => CachedAirQualityModel(
        airQuality: await _remote.getAirQuality(latitude: latitude, longitude: longitude),
        latitude: latitude,
        longitude: longitude,
      ),
      write: (model) => _local.writeAirQuality(model, _airQualityTtl),
    );
    return entry.toDomain();
  });

  @override
  Future<Either<GDException, CurrentWeatherEntity>> getCurrentWeather({required double latitude, required double longitude}) => guard(() async {
    final cached = await _local.readForecast();
    final cachedHere = cached != null && _isSamePlace(cachedLatitude: cached.value.latitude, cachedLongitude: cached.value.longitude, latitude: latitude, longitude: longitude)
        ? cached
        : null;
    final forecastTtl = (await _settings.readPreferences()).toDomain().refreshInterval.duration - _refreshSlack;
    final entry = await _cachedOrFetched(
      cached: cachedHere,
      ttl: forecastTtl,
      fetch: () async => CachedForecastModel(
        forecast: await _remote.getForecast(latitude: latitude, longitude: longitude),
        latitude: latitude,
        longitude: longitude,
      ),
      write: (model) => _local.writeForecast(model, forecastTtl),
    );
    return entry.toDomain();
  });

  @override
  Future<Either<GDException, void>> savePreferences(WeatherPreferencesEntity preferences) => guard(() => _settings.writePreferences(preferences.toModel()));

  @override
  Future<Either<GDException, List<WeatherCityEntity>>> searchCities({required String languageCode, required String query}) => guard(() async {
    final trimmed = query.trim();
    if (trimmed.length < SearchCitiesInput.minQueryLength) return const <WeatherCityEntity>[];
    return (await _remote.searchCities(languageCode: languageCode, query: trimmed)).toDomain();
  });

  @override
  Stream<Either<GDException, WeatherPreferencesEntity>> watchPreferences() => guardStream(_settings.watchPreferences().map((model) => model.toDomain()));

  // An entry younger than the TTL skips the network; the TTL in force now decides, so a shorter interval applies at once.
  // A failed fetch falls back to the older entry, marked stale, or fails when there is none.
  // A failed cache write still returns the fetched value: the next call fetches again.
  Future<GDCacheEntry<T>> _cachedOrFetched<T>({
    required GDCacheEntry<T>? cached,
    required Duration ttl,
    required Future<T> Function() fetch,
    required Future<void> Function(T) write,
  }) async {
    if (cached != null && !cached.isStale && clock.now().difference(cached.fetchedAt) < ttl) return cached;

    final T value;
    try {
      value = await fetch.call();
    } on GDException {
      if (cached != null) return GDCacheEntry(cached.value, cached.fetchedAt, isStale: true);
      rethrow;
    }
    final fetchedAt = clock.now();

    try {
      await write.call(value);
    } on Object catch (error, stackTrace) {
      // The error type only: a database error can quote the stored JSON, which holds the coordinates.
      _log.warning('Caching $T failed (${error.runtimeType})', null, stackTrace);
    }
    return GDCacheEntry(value, fetchedAt, isStale: false);
  }
}
