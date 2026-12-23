import 'package:clock/clock.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/fired_reminder_entity.dart';
import '../repositories/reminder_repo.dart';

// The firing to show now, or null. Those whose time to answer is over are logged as missed first.
final class CheckFiredRemindersUseCase with GDUseCase<void, FiredReminderEntity?> {
  const CheckFiredRemindersUseCase(this._repository);

  final ReminderRepository _repository;

  @override
  Future<Either<GDException, FiredReminderEntity?>> execute(void input) => TaskEither(_repository.findUnanswered).flatMap((unanswered) {
    final now = clock.now();
    final openAfter = now.subtract(FiredReminderEntity.answerWindow);
    // One dated further ahead was logged before the clock was set back, and would stay open until that time returns.
    final openUntil = now.add(FiredReminderEntity.answerWindow);
    final open = unanswered.where((fired) => fired.firedAt.isAfter(openAfter) && !fired.firedAt.isAfter(openUntil)).toList();
    // Most checks find nothing to close, and then never take the write lock the scheduler needs.
    if (open.length == unanswered.length) return TaskEither<GDException, FiredReminderEntity?>.right(open.firstOrNull);

    return TaskEither(() => _repository.closeUnansweredOutside(openAfter: openAfter, openUntil: openUntil, at: now)).map((_) => open.firstOrNull);
  }).run();
}
