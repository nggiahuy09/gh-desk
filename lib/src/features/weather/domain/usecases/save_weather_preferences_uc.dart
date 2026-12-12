import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/weather_preferences_entity.dart';
import '../repositories/weather_repo.dart';

final class SaveWeatherPreferencesUseCase with GDUseCase<WeatherPreferencesEntity, void> {
  const SaveWeatherPreferencesUseCase(this._repository);

  final WeatherRepository _repository;

  @override
  Future<Either<GDException, void>> execute(WeatherPreferencesEntity input) => _repository.savePreferences(input);
}
