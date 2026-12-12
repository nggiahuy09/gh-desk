import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/air_quality_entity.dart';
import '../repositories/weather_repo.dart';
import 'get_current_weather_uc.dart';

final class GetAirQualityUseCase with GDUseCase<WeatherPlaceInput, AirQualityEntity> {
  const GetAirQualityUseCase(this._repository);

  final WeatherRepository _repository;

  @override
  Future<Either<GDException, AirQualityEntity>> execute(WeatherPlaceInput input) => _repository.getAirQuality(latitude: input.latitude, longitude: input.longitude);
}
