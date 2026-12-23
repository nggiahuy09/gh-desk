import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../repositories/reminder_repo.dart';

final class WatchReminderFiringsUseCase with GDStreamUseCase<void, int> {
  const WatchReminderFiringsUseCase(this._repository);

  final ReminderRepository _repository;

  @override
  Stream<Either<GDException, int>> execute(void input) => _repository.watchFirings();
}
