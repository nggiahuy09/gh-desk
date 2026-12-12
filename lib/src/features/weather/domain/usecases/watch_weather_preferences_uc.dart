import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/weather_preferences_entity.dart';
import '../repositories/weather_repo.dart';

final class WatchWeatherPreferencesUseCase with GDStreamUseCase<void, WeatherPreferencesEntity> {
  const WatchWeatherPreferencesUseCase(this._repository);

  final WeatherRepository _repository;

  @override
  Stream<Either<GDException, WeatherPreferencesEntity>> execute(void input) => _repository.watchPreferences();
}
