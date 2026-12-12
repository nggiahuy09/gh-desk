import '../../../../../../base/gateway/cache/gd_cache_store.dart';
import 'models/cached_weather_model.dart';

final class WeatherLocalDatasource {
  const WeatherLocalDatasource(this._cache);

  final GDCacheStore _cache;

  static CachedAirQualityModel _airQualityOf(Object json) => CachedAirQualityModel.fromJson(json as Map<String, Object?>);

  static CachedForecastModel _forecastOf(Object json) => CachedForecastModel.fromJson(json as Map<String, Object?>);

  static const _airQualityKey = 'weather.airQuality';
  static const _forecastKey = 'weather.forecast';

  Future<GDCacheEntry<CachedAirQualityModel>?> readAirQuality() => _cache.read(_airQualityKey, _airQualityOf);

  Future<GDCacheEntry<CachedForecastModel>?> readForecast() => _cache.read(_forecastKey, _forecastOf);

  Future<void> writeAirQuality(CachedAirQualityModel model, Duration ttl) => _cache.write(_airQualityKey, model.toJson(), ttl);

  Future<void> writeForecast(CachedForecastModel model, Duration ttl) => _cache.write(_forecastKey, model.toJson(), ttl);
}
