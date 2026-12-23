import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/fired_reminder_entity.dart';
import '../entities/reminder_entity.dart';
import '../entities/reminder_firing_entity.dart';
import '../rules/reminder_schedule.dart';

abstract class ReminderRepository {
  Stream<Either<GDException, List<ReminderEntity>>> watchAll();

  Future<Either<GDException, ReminderEntity?>> findById(int id);

  Future<Either<GDException, int>> insert(ReminderEntity reminder);

  Future<Either<GDException, bool>> update(ReminderEntity reminder);

  Future<Either<GDException, bool>> setEnabled(int id, {required bool enabled});

  Future<Either<GDException, bool>> delete(int id);

  Future<Either<GDException, ReminderSchedule>> readSchedule();

  // Stores next and logs the firings together, so a crash in between never fires twice. A reminder deleted meanwhile is left out.
  // Null, with nothing saved, when the stored schedule is no longer current: another engine has just saved its own check.
  Future<Either<GDException, List<ReminderFiringEntity>?>> recordFirings(
    List<int> reminderIds, {
    required ReminderSchedule current,
    required ReminderSchedule next,
    required DateTime firedAt,
  });

  // Oldest first.
  Future<Either<GDException, List<FiredReminderEntity>>> findUnanswered();

  // Logs as missed every unanswered firing at or before openAfter, or after openUntil.
  Future<Either<GDException, void>> closeUnansweredOutside({required DateTime openAfter, required DateTime openUntil, required DateTime at});

  // False when it was already answered or missed; the first outcome stays.
  Future<Either<GDException, bool>> answer(int logId, ReminderAnswer answer, DateTime at);

  // Like answer, and the reminder fires again at until.
  Future<Either<GDException, bool>> snooze(int logId, {required DateTime at, required DateTime until});

  // The log id of each firing as it happens. One that comes while nothing listens is only found through findUnanswered.
  Stream<Either<GDException, int>> watchFirings();
}
