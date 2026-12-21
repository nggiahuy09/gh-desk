import 'package:drift/drift.dart';

import '../gd_database.dart';
import '../tables/reminder_logs_table.dart';
import '../tables/reminders_table.dart';

part 'reminders_dao.g.dart';

@DriftAccessor(tables: [RemindersTable, ReminderLogsTable])
final class RemindersDao extends DatabaseAccessor<GDDatabase> with _$RemindersDaoMixin {
  RemindersDao(super.attachedDatabase);

  Stream<List<ReminderRow>> watchAll() => (select(remindersTable)..orderBy([(row) => OrderingTerm.asc(row.id)])).watch();

  Future<ReminderRow?> findById(int id) => (select(remindersTable)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<bool> hasType(ReminderType type) async =>
      await (select(remindersTable)
            ..where((row) => row.type.equalsValue(type))
            ..limit(1))
          .getSingleOrNull() !=
      null;

  Future<int> insertReminder(RemindersTableCompanion reminder) => into(remindersTable).insert(reminder);

  Future<bool> updateReminder(ReminderRow reminder) => update(remindersTable).replace(reminder);

  Future<bool> setEnabled(int id, {required bool enabled}) async =>
      await (update(remindersTable)..where((row) => row.id.equals(id))).write(RemindersTableCompanion(enabled: Value(enabled))) > 0;

  // Its logs go with it (ON DELETE CASCADE).
  Future<bool> deleteReminder(int id) async => await (delete(remindersTable)..where((row) => row.id.equals(id))).go() > 0;

  Future<int> logFired(int reminderId, DateTime firedAt) => into(reminderLogsTable).insert(ReminderLogsTableCompanion.insert(reminderId: reminderId, firedAt: firedAt));

  // Only an unresolved log changes, so a late tap cannot overwrite the auto-dismiss "missed" (or the reverse).
  Future<bool> resolveLog(int logId, ReminderOutcome outcome, DateTime resolvedAt) async =>
      await (update(reminderLogsTable)..where((row) => row.id.equals(logId) & row.outcome.isNull())).write(
        ReminderLogsTableCompanion(outcome: Value(outcome), resolvedAt: Value(resolvedAt)),
      ) >
      0;

  // Drift compares DateTime columns by instant, but ORDER BY sees the stored text, which carries each value's own UTC offset.
  Stream<List<ReminderLogRow>> watchLogs({required DateTime from, required DateTime to}) =>
      (select(reminderLogsTable)
            ..where((row) => row.firedAt.isBiggerOrEqualValue(from) & row.firedAt.isSmallerThanValue(to))
            ..orderBy([(row) => OrderingTerm.asc(row.firedAt.julianday), (row) => OrderingTerm.asc(row.id)]))
          .watch();
}
