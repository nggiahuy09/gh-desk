import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/battery_alert_preferences_entity.dart';
import '../repositories/battery_alert_repo.dart';

final class SaveBatteryAlertPreferencesUseCase with GDUseCase<BatteryAlertPreferencesEntity, void> {
  const SaveBatteryAlertPreferencesUseCase(this._repository);

  final BatteryAlertRepository _repository;

  @override
  Future<Either<GDException, void>> execute(BatteryAlertPreferencesEntity input) => _repository.savePreferences(input);
}
