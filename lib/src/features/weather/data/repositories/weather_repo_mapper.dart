import '../../../../../base/gateway/cache/gd_cache_store.dart';
import '../../domain/entities/air_quality_entity.dart';
import '../../domain/entities/current_weather_entity.dart';
import '../../domain/entities/weather_condition_enum.dart';
import '../datasources/local/models/cached_weather_model.dart';

extension CachedAirQualityEntryMapper on GDCacheEntry<CachedAirQualityModel> {
  AirQualityEntity toDomain() => AirQualityEntity(fetchedAt, value.airQuality.current.usAqi, isStale: isStale);
}

extension CachedForecastEntryMapper on GDCacheEntry<CachedForecastModel> {
  CurrentWeatherEntity toDomain() {
    final current = value.forecast.current;
    return CurrentWeatherEntity(
      condition: WeatherCondition.fromRemote(current.weatherCode),
      fetchedAt: fetchedAt,
      temperatureCelsius: current.temperatureCelsius,
      isDay: current.isDay,
      isStale: isStale,
    );
  }
}
