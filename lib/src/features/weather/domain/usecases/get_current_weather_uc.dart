import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/current_weather_entity.dart';
import '../repositories/weather_repo.dart';

final class GetCurrentWeatherUseCase with GDUseCase<WeatherPlaceInput, CurrentWeatherEntity> {
  const GetCurrentWeatherUseCase(this._repository);

  final WeatherRepository _repository;

  @override
  Future<Either<GDException, CurrentWeatherEntity>> execute(WeatherPlaceInput input) => _repository.getCurrentWeather(latitude: input.latitude, longitude: input.longitude);
}

// Where to get the weather for; GetAirQualityUseCase takes it too.
final class WeatherPlaceInput {
  const WeatherPlaceInput({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}
