import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/reminder_entity.dart';
import '../repositories/reminder_repo.dart';

final class WatchRemindersUseCase with GDStreamUseCase<void, List<ReminderEntity>> {
  const WatchRemindersUseCase(this._repository);

  final ReminderRepository _repository;

  @override
  Stream<Either<GDException, List<ReminderEntity>>> execute(void input) => _repository.watchAll();
}
