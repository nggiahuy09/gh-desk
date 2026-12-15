import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/battery_entity.dart';
import '../repositories/battery_repo.dart';

final class WatchBatteryUseCase with GDStreamUseCase<void, BatteryEntity> {
  const WatchBatteryUseCase(this._repository);

  final BatteryRepository _repository;

  @override
  Stream<Either<GDException, BatteryEntity>> execute(void input) => _repository.watchBattery();
}
