import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/reminder_firing_entity.dart';
import '../repositories/reminder_repo.dart';

// One scheduler step at the given time: logs the reminders that are due and stores when each fires next.
final class FireDueRemindersUseCase with GDUseCase<DateTime, FireDueRemindersOutput> {
  const FireDueRemindersUseCase(this._repository);

  final ReminderRepository _repository;

  @override
  Future<Either<GDException, FireDueRemindersOutput>> execute(DateTime input) => TaskEither(() => _repository.watchAll().first)
      .flatMap(
        (reminders) => TaskEither(_repository.readSchedule).flatMap((schedule) {
          final (:dueIds, :next) = schedule.advance(reminders, input);
          if (dueIds.isEmpty && next == schedule) return TaskEither.right(FireDueRemindersOutput(firings: const [], nextDueAt: next.nextDueAt));

          return TaskEither(() => _repository.recordFirings(dueIds, firedAt: input, next: next)).map(
            (firings) => FireDueRemindersOutput(firings: firings, nextDueAt: next.nextDueAt),
          );
        }),
      )
      .run();
}

@immutable
final class FireDueRemindersOutput {
  const FireDueRemindersOutput({required List<ReminderFiringEntity> firings, this.nextDueAt}) : _firings = firings;

  final List<ReminderFiringEntity> _firings;
  final DateTime? nextDueAt;

  List<ReminderFiringEntity> get firings => List.unmodifiable(_firings);
}
