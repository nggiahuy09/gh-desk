import '../../../../../base/gateway/cache/gd_cache_store.dart';
import '../../domain/entities/air_quality_entity.dart';
import '../../domain/entities/current_weather_entity.dart';
import '../../domain/entities/weather_city_entity.dart';
import '../../domain/entities/weather_condition_enum.dart';
import '../../domain/entities/weather_preferences_entity.dart';
import '../../domain/entities/weather_refresh_interval_enum.dart';
import '../../domain/entities/weather_temperature_unit_enum.dart';
import '../datasources/local/models/cached_weather_model.dart';
import '../datasources/local/models/weather_preferences_model.dart';
import '../datasources/remote/models/city_search_model.dart';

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

extension CitySearchModelMapper on CitySearchModel {
  // Places that would show the same name and region keep only the first, the better match.
  List<WeatherCityEntity> toDomain() {
    final seen = <(String, String?)>{};
    return [
      for (final result in results)
        if (seen.add((result.name, result._region))) WeatherCityEntity(name: result.name, latitude: result.latitude, longitude: result.longitude, region: result._region),
    ];
  }
}

extension on CitySearchResultModel {
  // The province tells places apart; when it is the city itself (Đà Nẵng · Đà Nẵng) the country says more.
  String? get _region {
    final admin1 = this.admin1;
    return admin1 == null || admin1 == name ? country : admin1;
  }
}

extension WeatherPreferencesModelMapper on WeatherPreferencesModel? {
  WeatherPreferencesEntity toDomain() => WeatherPreferencesEntity(
    refreshInterval: WeatherRefreshInterval.fromStored(this?.refreshMinutes),
    unit: WeatherTemperatureUnit.fromStored(this?.unit),
  );
}

extension WeatherPreferencesEntityMapper on WeatherPreferencesEntity {
  WeatherPreferencesModel toModel() => WeatherPreferencesModel(unit: unit.toStored(), refreshMinutes: refreshInterval.toStored());
}
