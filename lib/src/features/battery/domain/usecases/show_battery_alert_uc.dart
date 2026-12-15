import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/battery_alert_enum.dart';
import '../entities/battery_entity.dart';
import '../repositories/battery_alert_repo.dart';

final class ShowBatteryAlertUseCase with GDUseCase<ShowBatteryAlertInput, void> {
  const ShowBatteryAlertUseCase(this._repository);

  final BatteryAlertRepository _repository;

  @override
  Future<Either<GDException, void>> execute(ShowBatteryAlertInput input) => _repository.show(input.alert, input.battery);
}

// The reading that raised the alert gives its numbers (temperature, level).
@immutable
final class ShowBatteryAlertInput {
  const ShowBatteryAlertInput(this.battery, this.alert);

  final BatteryEntity battery;
  final BatteryAlert alert;
}
