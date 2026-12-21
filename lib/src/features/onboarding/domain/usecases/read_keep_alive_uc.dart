import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/keep_alive_status.dart';
import '../repositories/keep_alive_repo.dart';

final class ReadKeepAliveUseCase with GDUseCase<Unit, KeepAliveStatus> {
  const ReadKeepAliveUseCase(this._repository);

  final KeepAliveRepository _repository;

  @override
  Future<Either<GDException, KeepAliveStatus>> execute(Unit input) => _repository.read();
}
