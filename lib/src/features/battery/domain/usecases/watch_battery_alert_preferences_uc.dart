import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/battery_alert_preferences_entity.dart';
import '../repositories/battery_alert_repo.dart';

final class WatchBatteryAlertPreferencesUseCase with GDStreamUseCase<void, BatteryAlertPreferencesEntity> {
  const WatchBatteryAlertPreferencesUseCase(this._repository);

  final BatteryAlertRepository _repository;

  @override
  Stream<Either<GDException, BatteryAlertPreferencesEntity>> execute(void input) => _repository.watchPreferences();
}
