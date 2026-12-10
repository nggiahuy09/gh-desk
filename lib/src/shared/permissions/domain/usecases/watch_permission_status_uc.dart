import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/permission_kind_enum.dart';
import '../entities/permission_status_enum.dart';
import '../repositories/permission_repo.dart';

final class WatchPermissionStatusUseCase with GDStreamUseCase<PermissionKind, PermissionStatus> {
  const WatchPermissionStatusUseCase(this._repository);

  final PermissionRepository _repository;

  // A kind missing from the checked map counts as unavailable.
  @override
  Stream<Either<GDException, PermissionStatus>> execute(PermissionKind input) =>
      _repository.watch({input}).map((result) => result.map((statuses) => statuses[input] ?? PermissionStatus.unavailable));
}
