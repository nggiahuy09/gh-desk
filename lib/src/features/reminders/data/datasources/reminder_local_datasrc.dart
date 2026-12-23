import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

import '../../../../../base/gateway/database/gd_database.dart';
import '../../../../../base/gateway/database/tables/reminder_logs_table.dart';
import '../../../../../base/gateway/database/tables/reminders_table.dart';

typedef ReminderScheduleTimes = ({DateTime anchor, DateTime dueAt, DateTime? snoozedUntil});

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
          final snoozedUntil = value['snoozedUntil'];
          entries[id] = (
            anchor: DateTime.fromMicrosecondsSinceEpoch(anchor),
            dueAt: DateTime.fromMicrosecondsSinceEpoch(dueAt),
            snoozedUntil: snoozedUntil is int ? DateTime.fromMicrosecondsSinceEpoch(snoozedUntil) : null,
          );
          continue;
        }
      }
      _log.warning('Ignored unreadable entry under $_scheduleKey');
    }
    return entries;
  }

  static const _seededKey = 'reminders.seededTypes';
  // Written before the types were listed one by one: water and eye break were seeded.
  static const _oldSeededKey = 'reminders.defaultsSeeded';
  static const _scheduleKey = 'reminders.schedule';

  static final _log = Logger('Reminders');

  // Adds each default whose type was never seeded, so one the user deleted stays deleted and one a later version adds still comes.
  // Every call comes through here, so the write lock is taken only while a default may still be missing.
  Future<void> seedDefaults(List<RemindersTableCompanion> defaults) async {
    final types = {for (final reminder in defaults) reminder.type.value.name};
    if ((await _seededTypes()).containsAll(types)) return;

    await _database.writeTransaction(() async {
      final seeded = await _seededTypes();
      final reminders = _database.remindersDao;
      for (final reminder in defaults) {
        final type = reminder.type.value;
        if (!seeded.contains(type.name) && !await reminders.hasType(type)) await reminders.insertReminder(reminder);
      }
      await _database.settingsDao.write(_seededKey, [...seeded.union(types)]);
      await _database.settingsDao.remove(_oldSeededKey);
    });
  }

  Stream<List<ReminderRow>> watchAll() => _database.remindersDao.watchAll();

  Future<ReminderRow?> findById(int id) => _database.remindersDao.findById(id);

  Future<int> insert(RemindersTableCompanion reminder) => _database.remindersDao.insertReminder(reminder);

  Future<bool> update(ReminderRow reminder) => _database.remindersDao.updateReminder(reminder);

  Future<bool> setEnabled(int id, {required bool enabled}) => _database.remindersDao.setEnabled(id, enabled: enabled);

  Future<bool> delete(int id) => _database.remindersDao.deleteReminder(id);

  Future<Map<int, ReminderScheduleTimes>> readSchedule() async => await _database.settingsDao.read(_scheduleKey, _scheduleOf) ?? const {};

  // Returns the new log id of each reminder that still exists, or null when the stored schedule is no longer current.
  Future<Map<int, int>?> recordFirings(
    List<int> reminderIds, {
    required Map<int, ReminderScheduleTimes> current,
    required Map<int, ReminderScheduleTimes> next,
    required DateTime firedAt,
  }) => _database.writeTransaction(() async {
    if (!mapEquals(await readSchedule(), current)) return null;

    await _writeSchedule(next);

    final reminders = _database.remindersDao;
    return {
      for (final id in reminderIds)
        if (await reminders.findById(id) != null) id: await reminders.logFired(id, firedAt),
    };
  });

  Future<List<(ReminderLogRow, ReminderRow)>> findUnresolvedLogs() => _database.remindersDao.findUnresolvedLogs();

  Future<void> missLogsOutside({required DateTime openAfter, required DateTime openUntil, required DateTime resolvedAt}) =>
      _database.remindersDao.missLogsOutside(openAfter: openAfter, openUntil: openUntil, resolvedAt: resolvedAt);

  Future<bool> resolveLog(int logId, ReminderOutcome outcome, DateTime resolvedAt) => _database.remindersDao.resolveLog(logId, outcome, resolvedAt);

  // The log and the schedule change together, so a snoozed reminder always comes back.
  Future<bool> snooze(int logId, {required DateTime resolvedAt, required DateTime until}) => _database.writeTransaction(() async {
    final log = await _database.remindersDao.findLog(logId);
    if (log == null || !await resolveLog(logId, ReminderOutcome.snoozed, resolvedAt)) return false;

    final schedule = await readSchedule();
    // A reminder switched off since it fired has no entry, and stays quiet.
    if (schedule[log.reminderId] case (:final anchor, :final dueAt, snoozedUntil: _)) {
      await _writeSchedule({...schedule, log.reminderId: (anchor: anchor, dueAt: dueAt, snoozedUntil: until)});
    }
    return true;
  });

  Future<void> _writeSchedule(Map<int, ReminderScheduleTimes> schedule) => _database.settingsDao.write(_scheduleKey, {
    for (final MapEntry(key: id, value: (:anchor, :dueAt, :snoozedUntil)) in schedule.entries)
      '$id': {
        'anchor': anchor.microsecondsSinceEpoch,
        'dueAt': dueAt.microsecondsSinceEpoch,
        if (snoozedUntil != null) 'snoozedUntil': snoozedUntil.microsecondsSinceEpoch,
      },
  });

  Future<Set<String>> _seededTypes() async {
    final seeded = await _database.settingsDao.read(_seededKey, (json) => Set<String>.from(json as List<Object?>));
    if (seeded != null) return seeded;

    final hasOldSeed = await _database.settingsDao.read(_oldSeededKey, (json) => json as bool) ?? false;
    return hasOldSeed ? {ReminderType.water.name, ReminderType.eyeBreak.name} : const {};
  }
}
