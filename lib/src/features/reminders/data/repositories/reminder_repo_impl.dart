import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../base/gateway/database/gd_database.dart';
import '../../../../../base/gateway/database/tables/reminders_table.dart' as storage;
import '../../../../../di/di.dart';
import '../../domain/entities/reminder_entity.dart';
import '../../domain/entities/reminder_firing_entity.dart';
import '../../domain/repositories/reminder_repo.dart';
import '../../domain/rules/reminder_schedule.dart';
import '../datasources/reminder_local_datasrc.dart';
import 'reminder_repo_mapper.dart';

final class ReminderRepositoryImpl extends ReminderRepository with GDRepository {
  final ReminderLocalDatasource _local = getIt.get<ReminderLocalDatasource>();

  static const _defaults = [
    RemindersTableCompanion(type: Value(storage.ReminderType.water), ruleKind: Value(storage.ReminderRuleKind.interval), intervalMinutes: Value(60)),
    RemindersTableCompanion(type: Value(storage.ReminderType.eyeBreak), ruleKind: Value(storage.ReminderRuleKind.interval), intervalMinutes: Value(20)),
  ];

  @override
  Stream<Either<GDException, List<ReminderEntity>>> watchAll() => guardStream(_watchAll());

  @override
  Future<Either<GDException, ReminderEntity?>> findById(int id) => guard(() async {
    await _local.seedDefaults(_defaults);
    return (await _local.findById(id))?.toDomain();
  });

  @override
  Future<Either<GDException, int>> insert(ReminderEntity reminder) => guard(() async {
    await _local.seedDefaults(_defaults);
    return _local.insert(reminder.toRow().toCompanion(false).copyWith(id: const Value.absent()));
  });

  @override
  Future<Either<GDException, bool>> update(ReminderEntity reminder) => guard(() async {
    await _local.seedDefaults(_defaults);
    return _local.update(reminder.toRow());
  });

  @override
  Future<Either<GDException, bool>> setEnabled(int id, {required bool enabled}) => guard(() async {
    await _local.seedDefaults(_defaults);
    return _local.setEnabled(id, enabled: enabled);
  });

  @override
  Future<Either<GDException, bool>> delete(int id) => guard(() async {
    await _local.seedDefaults(_defaults);
    return _local.delete(id);
  });

  @override
  Future<Either<GDException, ReminderSchedule>> readSchedule() => guard(() async {
    final entries = await _local.readSchedule();
    return ReminderSchedule({for (final MapEntry(key: id, value: (:anchor, :dueAt)) in entries.entries) id: ReminderScheduleEntry(anchor: anchor, dueAt: dueAt)});
  });

  @override
  Future<Either<GDException, List<ReminderFiringEntity>>> recordFirings(List<int> reminderIds, {required DateTime firedAt, required ReminderSchedule next}) => guard(() async {
    final logIds = await _local.recordFirings(
      reminderIds,
      firedAt: firedAt,
      schedule: next.entries.map((id, entry) => MapEntry(id, (anchor: entry.anchor, dueAt: entry.dueAt))),
    );
    return [for (final MapEntry(key: reminderId, value: logId) in logIds.entries) ReminderFiringEntity(firedAt: firedAt, logId: logId, reminderId: reminderId)];
  });

  Stream<List<ReminderEntity>> _watchAll() async* {
    await _local.seedDefaults(_defaults);
    yield* _local.watchAll().map((rows) => List.unmodifiable(rows.map((row) => row.toDomain())));
  }
}
