import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/feature_registry.dart';
import '../entities/feature_status_entity.dart';
import '../repositories/feature_registry_repo.dart';

// Every module's status in registry order, again on each change of a stored switch.
final class WatchFeatureStatusesUseCase with GDStreamUseCase<void, List<FeatureStatusEntity>> {
  const WatchFeatureStatusesUseCase(this._registry, this._repository);

  final FeatureRegistry _registry;
  final FeatureRegistryRepository _repository;

  @override
  Stream<Either<GDException, List<FeatureStatusEntity>>> execute(void input) => _repository.watchEnabledFlags(_registry.ids).map((result) => result.map(_registry.resolve));
}
