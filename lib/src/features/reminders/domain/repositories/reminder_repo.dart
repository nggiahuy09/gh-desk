import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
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
  // Nothing is saved or fired when the stored schedule is no longer current: another engine has just handled the same firings.
  Future<Either<GDException, List<ReminderFiringEntity>>> recordFirings(
    List<int> reminderIds, {
    required ReminderSchedule current,
    required ReminderSchedule next,
    required DateTime firedAt,
  });
}
