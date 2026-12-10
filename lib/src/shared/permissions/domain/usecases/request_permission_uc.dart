import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/permission_kind_enum.dart';
import '../entities/permission_status_enum.dart';
import '../repositories/permission_repo.dart';

final class RequestPermissionUseCase with GDUseCase<PermissionKind, PermissionStatus> {
  const RequestPermissionUseCase(this._repository);

  final PermissionRepository _repository;

  @override
  Future<Either<GDException, PermissionStatus>> execute(PermissionKind input) => _repository.request(input);
}
