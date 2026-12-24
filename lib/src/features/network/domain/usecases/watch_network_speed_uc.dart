import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/network_speed_entity.dart';
import '../repositories/network_repo.dart';

final class WatchNetworkSpeedUseCase with GDStreamUseCase<void, NetworkSpeedEntity> {
  const WatchNetworkSpeedUseCase(this._repository);

  final NetworkRepository _repository;

  @override
  Stream<Either<GDException, NetworkSpeedEntity>> execute(void input) => _repository.watchSpeed();
}
