import '../../../../../base/gateway/database/gd_database.dart';

final class ReminderLocalDatasource {
  ReminderLocalDatasource(this._database);

  final GDDatabase _database;

  static const _seedKey = 'reminders.defaultsSeeded';

  Future<void> seedDefaults(List<RemindersTableCompanion> defaults) => _database.transaction(() async {
    final settings = _database.settingsDao;
    if (await settings.read(_seedKey, (json) => json as bool) ?? false) return;

    final reminders = _database.remindersDao;
    for (final reminder in defaults) {
      if (!await reminders.hasType(reminder.type.value)) {
        await reminders.insertReminder(reminder);
      }
    }
    await settings.write(_seedKey, true);
  });

  Stream<List<ReminderRow>> watchAll() => _database.remindersDao.watchAll();

  Future<ReminderRow?> findById(int id) => _database.remindersDao.findById(id);

  Future<int> insert(RemindersTableCompanion reminder) => _database.remindersDao.insertReminder(reminder);

  Future<bool> update(ReminderRow reminder) => _database.remindersDao.updateReminder(reminder);

  Future<bool> setEnabled(int id, {required bool enabled}) => _database.remindersDao.setEnabled(id, enabled: enabled);

  Future<bool> delete(int id) => _database.remindersDao.deleteReminder(id);
}
