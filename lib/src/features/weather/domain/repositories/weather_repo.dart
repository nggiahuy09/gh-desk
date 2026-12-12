import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/air_quality_entity.dart';
import '../entities/current_weather_entity.dart';
import '../entities/weather_city_entity.dart';
import '../entities/weather_preferences_entity.dart';

abstract class WeatherRepository {
  // Each get serves its cache while fresh, otherwise fetches; when the fetch fails it serves the last value for the same place, marked stale.
  Future<Either<GDException, AirQualityEntity>> getAirQuality({required double latitude, required double longitude});

  // Fresh for a minute less than the refresh interval the user picked.
  Future<Either<GDException, CurrentWeatherEntity>> getCurrentWeather({required double latitude, required double longitude});

  Future<Either<GDException, void>> savePreferences(WeatherPreferencesEntity preferences);

  // Best match first, named in the given language; a query under two characters finds nothing without asking.
  Future<Either<GDException, List<WeatherCityEntity>>> searchCities({required String languageCode, required String query});

  // The stored preferences now, then again on every change.
  Stream<Either<GDException, WeatherPreferencesEntity>> watchPreferences();
}
