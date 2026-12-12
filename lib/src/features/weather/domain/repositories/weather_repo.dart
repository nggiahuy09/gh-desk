import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/air_quality_entity.dart';
import '../entities/current_weather_entity.dart';

// Each call serves its cache while fresh, otherwise fetches; when the fetch fails it serves the last value for the same place, marked stale.
abstract class WeatherRepository {
  Future<Either<GDException, AirQualityEntity>> getAirQuality({required double latitude, required double longitude});

  Future<Either<GDException, CurrentWeatherEntity>> getCurrentWeather({required double latitude, required double longitude});
}
