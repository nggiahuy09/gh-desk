import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/battery_alert_enum.dart';
import '../repositories/battery_alert_repo.dart';

final class ReadRaisedBatteryAlertsUseCase with GDUseCase<void, Set<BatteryAlert>> {
  const ReadRaisedBatteryAlertsUseCase(this._repository);

  final BatteryAlertRepository _repository;

  @override
  Future<Either<GDException, Set<BatteryAlert>>> execute(void input) => _repository.readRaisedAlerts();
}
