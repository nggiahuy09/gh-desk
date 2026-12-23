import 'package:clock/clock.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../repositories/reminder_repo.dart';
import '../rules/reminder_schedule.dart';

// Puts off the firing with the given log id; false when it was already answered or missed.
final class SnoozeReminderUseCase with GDUseCase<int, bool> {
  const SnoozeReminderUseCase(this._repository);

  final ReminderRepository _repository;

  @override
  Future<Either<GDException, bool>> execute(int input) {
    final now = clock.now();
    return _repository.snooze(input, at: now, until: now.add(ReminderSchedule.snoozeDuration));
  }
}
