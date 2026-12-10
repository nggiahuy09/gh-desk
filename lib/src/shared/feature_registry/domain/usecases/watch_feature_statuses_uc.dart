import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../../../../../base/extensions/stream_extension.dart';
import '../../../permissions/domain/entities/permission_kind_enum.dart';
import '../../../permissions/domain/entities/permission_status_enum.dart';
import '../../../permissions/domain/repositories/permission_repo.dart';
import '../entities/feature_registry.dart';
import '../entities/feature_status_entity.dart';
import '../repositories/feature_registry_repo.dart';

// Every module's status in registry order, again on each change of a stored switch or a needed permission.
final class WatchFeatureStatusesUseCase with GDStreamUseCase<void, List<FeatureStatusEntity>> {
  const WatchFeatureStatusesUseCase(this._registry, this._featureRepository, this._permissionRepository);

  final FeatureRegistry _registry;
  final FeatureRegistryRepository _featureRepository;
  final PermissionRepository _permissionRepository;

  @override
  Stream<Either<GDException, List<FeatureStatusEntity>>> execute(void input) =>
      _featureRepository.watchEnabledFlags(_registry.ids).combineLatestWith(_permissionRepository.watch(_registry.permissions), _resolve);

  // The switches' failure wins when both fail.
  Either<GDException, List<FeatureStatusEntity>> _resolve(
    Either<GDException, Map<String, bool>> enabledFlags,
    Either<GDException, Map<PermissionKind, PermissionStatus>> permissionStatuses,
  ) => enabledFlags.flatMap((flags) => permissionStatuses.map((statuses) => _registry.resolve(flags, statuses)));
}
