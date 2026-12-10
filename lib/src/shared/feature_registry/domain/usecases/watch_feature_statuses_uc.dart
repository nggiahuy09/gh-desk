import 'package:fpdart/fpdart.dart';
import 'package:logging/logging.dart';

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

  static final _log = Logger('FeatureRegistry');

  @override
  Stream<Either<GDException, List<FeatureStatusEntity>>> execute(void input) =>
      _featureRepository.watchEnabledFlags(_registry.ids).combineLatestWith(_permissionRepository.watch(_registry.permissions), _resolve);

  // A failed permission check is not returned: every needed permission then counts as missing,
  // so only modules that need one stop, and the others keep their switches.
  Either<GDException, List<FeatureStatusEntity>> _resolve(
    Either<GDException, Map<String, bool>> enabledFlags,
    Either<GDException, Map<PermissionKind, PermissionStatus>> permissionStatuses,
  ) => enabledFlags.map((flags) => _registry.resolve(flags, _grantedOrNone(permissionStatuses)));

  Map<PermissionKind, PermissionStatus> _grantedOrNone(Either<GDException, Map<PermissionKind, PermissionStatus>> permissionStatuses) => permissionStatuses.fold((failure) {
    _log.warning('Permission check failed; modules needing a permission stay off', failure.error, failure.stackTrace);
    return const {};
  }, (statuses) => statuses);
}
