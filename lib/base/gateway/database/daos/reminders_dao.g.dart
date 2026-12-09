// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminders_dao.dart';

// ignore_for_file: type=lint
mixin _$RemindersDaoMixin on DatabaseAccessor<GDDatabase> {
  $RemindersTableTable get remindersTable => attachedDatabase.remindersTable;
  $ReminderLogsTableTable get reminderLogsTable =>
      attachedDatabase.reminderLogsTable;
  RemindersDaoManager get managers => RemindersDaoManager(this);
}

class RemindersDaoManager {
  final _$RemindersDaoMixin _db;
  RemindersDaoManager(this._db);
  $$RemindersTableTableTableManager get remindersTable =>
      $$RemindersTableTableTableManager(
        _db.attachedDatabase,
        _db.remindersTable,
      );
  $$ReminderLogsTableTableTableManager get reminderLogsTable =>
      $$ReminderLogsTableTableTableManager(
        _db.attachedDatabase,
        _db.reminderLogsTable,
      );
}
