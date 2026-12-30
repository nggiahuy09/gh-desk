import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../repositories/hotspot_repo.dart';

final class WatchHotspotEnabledUseCase with GDStreamUseCase<void, bool> {
  const WatchHotspotEnabledUseCase(this._repository);

  final HotspotRepository _repository;

  @override
  Stream<Either<GDException, bool>> execute(void input) => _repository.watchEnabled();
}
