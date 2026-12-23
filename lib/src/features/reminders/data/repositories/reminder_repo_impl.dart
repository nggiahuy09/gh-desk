import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../base/gateway/database/gd_database.dart';
import '../../../../../base/gateway/database/tables/reminders_table.dart' as storage;
import '../../../../../di/di.dart';
import '../../domain/entities/fired_reminder_entity.dart';
import '../../domain/entities/reminder_active_hours.dart';
import '../../domain/entities/reminder_entity.dart';
import '../../domain/entities/reminder_firing_entity.dart';
import '../../domain/repositories/reminder_repo.dart';
import '../../domain/rules/reminder_schedule.dart';
import '../datasources/reminder_foreground_datasrc.dart';
import '../datasources/reminder_local_datasrc.dart';
import 'reminder_repo_mapper.dart';

final class ReminderRepositoryImpl extends ReminderRepository with GDRepository {
  final ReminderForegroundDatasource _foreground = getIt.get<ReminderForegroundDatasource>();
  final ReminderLocalDatasource _local = getIt.get<ReminderLocalDatasource>();

  // The interval ones keep quiet at night. The order is the one Settings lists them in.
  static const _defaults = [
    RemindersTableCompanion(
      type: Value(storage.ReminderType.water),
      ruleKind: Value(storage.ReminderRuleKind.interval),
      intervalMinutes: Value(60),
      activeFromMinute: Value(ReminderActiveHours.defaultFromMinute),
      activeToMinute: Value(ReminderActiveHours.defaultToMinute),
    ),
    RemindersTableCompanion(
      type: Value(storage.ReminderType.eyeBreak),
      ruleKind: Value(storage.ReminderRuleKind.interval),
      intervalMinutes: Value(20),
      activeFromMinute: Value(ReminderActiveHours.defaultFromMinute),
      activeToMinute: Value(ReminderActiveHours.defaultToMinute),
    ),
    RemindersTableCompanion(
      type: Value(storage.ReminderType.standUp),
      ruleKind: Value(storage.ReminderRuleKind.interval),
      intervalMinutes: Value(60),
      activeFromMinute: Value(ReminderActiveHours.defaultFromMinute),
      activeToMinute: Value(ReminderActiveHours.defaultToMinute),
      enabled: Value(false),
    ),
    RemindersTableCompanion(type: Value(storage.ReminderType.bedtime), ruleKind: Value(storage.ReminderRuleKind.daily), dailyAtMinute: Value(23 * 60 + 30)),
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
  Future<Either<GDException, ReminderSchedule>> readSchedule() => guard(() async => (await _local.readSchedule()).toDomain());

  @override
  Future<Either<GDException, List<ReminderFiringEntity>?>> recordFirings(
    List<int> reminderIds, {
    required ReminderSchedule current,
    required ReminderSchedule next,
    required DateTime firedAt,
  }) => guard(() async {
    final logIds = await _local.recordFirings(reminderIds, current: current.toTimes(), next: next.toTimes(), firedAt: firedAt);
    if (logIds == null) return null;
    return [for (final MapEntry(key: reminderId, value: logId) in logIds.entries) ReminderFiringEntity(firedAt: firedAt, logId: logId, reminderId: reminderId)];
  });

  @override
  Future<Either<GDException, List<FiredReminderEntity>>> findUnanswered() => guard(() async => List.unmodifiable((await _local.findUnresolvedLogs()).map((log) => log.toDomain())));

  @override
  Future<Either<GDException, void>> closeUnansweredOutside({required DateTime openAfter, required DateTime openUntil, required DateTime at}) =>
      guard(() => _local.missLogsOutside(openAfter: openAfter, openUntil: openUntil, resolvedAt: at));

  @override
  Future<Either<GDException, bool>> answer(int logId, ReminderAnswer answer, DateTime at) => guard(() => _local.resolveLog(logId, answer.toOutcome(), at));

  @override
  Future<Either<GDException, bool>> snooze(int logId, {required DateTime at, required DateTime until}) => guard(() => _local.snooze(logId, resolvedAt: at, until: until));

  @override
  Stream<Either<GDException, int>> watchFirings() => guardStream(_foreground.watchFirings());

  Stream<List<ReminderEntity>> _watchAll() async* {
    await _local.seedDefaults(_defaults);
    yield* _local.watchAll().map((rows) => List.unmodifiable(rows.map((row) => row.toDomain())));
  }
}
