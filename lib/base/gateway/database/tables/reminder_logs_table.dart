import 'package:drift/drift.dart';

import 'reminders_table.dart';

// One row per time a reminder fired; outcome and resolvedAt stay null while its card is showing.
@DataClassName('ReminderLogRow')
@TableIndex(name: 'reminder_logs_reminder_id', columns: {#reminderId})
class ReminderLogsTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get reminderId => integer().references(RemindersTable, #id, onDelete: KeyAction.cascade)();

  DateTimeColumn get firedAt => dateTime()();

  TextColumn get outcome => textEnum<ReminderOutcome>().nullable()();

  DateTimeColumn get resolvedAt => dateTime().nullable()();

  @override
  List<String> get customConstraints => const ['CHECK ((outcome IS NULL) = (resolved_at IS NULL))'];

  @override
  String get tableName => 'reminder_logs';
}

// Stored by name: renaming a value needs a migration. missed = the card closed itself unanswered.
enum ReminderOutcome { done, snoozed, skipped, missed }
