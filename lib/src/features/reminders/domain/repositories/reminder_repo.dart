import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/reminder_entity.dart';

abstract class ReminderRepository {
  Stream<Either<GDException, List<ReminderEntity>>> watchAll();

  Future<Either<GDException, ReminderEntity?>> findById(int id);

  Future<Either<GDException, int>> insert(ReminderEntity reminder);

  Future<Either<GDException, bool>> update(ReminderEntity reminder);

  Future<Either<GDException, bool>> setEnabled(int id, {required bool enabled});

  Future<Either<GDException, bool>> delete(int id);
}
