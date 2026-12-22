import 'package:logging/logging.dart';

import '../../../../../base/gateway/database/gd_database.dart';

typedef ReminderScheduleTimes = ({DateTime anchor, DateTime dueAt});

final class ReminderLocalDatasource {
  ReminderLocalDatasource(this._database);

  final GDDatabase _database;

  // An entry that cannot be read is left out with a warning, so only that reminder starts its interval again.
  static Map<int, ReminderScheduleTimes> _scheduleOf(Object json) {
    final entries = <int, ReminderScheduleTimes>{};
    if (json is! Map<String, Object?>) {
      _log.warning('Ignored unreadable value under $_scheduleKey (${json.runtimeType})');
      return entries;
    }
    for (final MapEntry(:key, :value) in json.entries) {
      final id = int.tryParse(key);
      if (id != null && value is Map<String, Object?>) {
        if (value case {'anchor': final int anchor, 'dueAt': final int dueAt}) {
          entries[id] = (anchor: DateTime.fromMicrosecondsSinceEpoch(anchor), dueAt: DateTime.fromMicrosecondsSinceEpoch(dueAt));
          continue;
        }
      }
      _log.warning('Ignored unreadable entry under $_scheduleKey');
    }
    return entries;
  }

  static const _seedKey = 'reminders.defaultsSeeded';
  static const _scheduleKey = 'reminders.schedule';

  static final _log = Logger('Reminders');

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

  Future<Map<int, ReminderScheduleTimes>> readSchedule() async => await _database.settingsDao.read(_scheduleKey, _scheduleOf) ?? const {};

  // Returns the new log id of each reminder that still exists. The write comes first: a transaction that starts with a read fails at once,
  // without waiting, when the other engine writes in between.
  Future<Map<int, int>> recordFirings(List<int> reminderIds, {required DateTime firedAt, required Map<int, ReminderScheduleTimes> schedule}) => _database.transaction(() async {
    await _database.settingsDao.write(_scheduleKey, {
      for (final MapEntry(key: id, value: (:anchor, :dueAt)) in schedule.entries) '$id': {'anchor': anchor.microsecondsSinceEpoch, 'dueAt': dueAt.microsecondsSinceEpoch},
    });

    final reminders = _database.remindersDao;
    return {
      for (final id in reminderIds)
        if (await reminders.findById(id) != null) id: await reminders.logFired(id, firedAt),
    };
  });
}
