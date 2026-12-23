import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/water_preferences_entity.dart';
import '../repositories/water_repo.dart';

// Applies one change to the stored preferences. When they cannot be read nothing is saved, so the defaults never replace them.
final class UpdateWaterPreferencesUseCase with GDUseCase<WaterPreferencesEntity Function(WaterPreferencesEntity preferences), void> {
  const UpdateWaterPreferencesUseCase(this._repository);

  final WaterRepository _repository;

  @override
  Future<Either<GDException, void>> execute(WaterPreferencesEntity Function(WaterPreferencesEntity preferences) input) =>
      TaskEither(() => _repository.watchPreferences().first).flatMap((preferences) => TaskEither(() => _repository.savePreferences(input.call(preferences)))).run();
}
