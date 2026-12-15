import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/battery_alert_enum.dart';
import '../repositories/battery_alert_repo.dart';

final class SaveRaisedBatteryAlertsUseCase with GDUseCase<Set<BatteryAlert>, void> {
  const SaveRaisedBatteryAlertsUseCase(this._repository);

  final BatteryAlertRepository _repository;

  @override
  Future<Either<GDException, void>> execute(Set<BatteryAlert> input) => _repository.saveRaisedAlerts(input);
}
