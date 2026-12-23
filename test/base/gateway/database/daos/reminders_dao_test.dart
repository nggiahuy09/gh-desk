import 'package:drift/drift.dart' show InvalidDataException, Value, Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/daos/reminders_dao.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/base/gateway/database/tables/reminder_logs_table.dart';
import 'package:gh_deck/base/gateway/database/tables/reminders_table.dart';

final _firedAt = DateTime.utc(2026, 12, 9, 3);

void main() {
  late GDDatabase database;
  late RemindersDao dao;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    dao = database.remindersDao;
    addTearDown(database.close);
  });

  group('reminders', () {
    test('an interval reminder reads back as written, enabled and quiet during Focus by default', () async {
      final id = await dao.insertReminder(_water());

      expect(
        await dao.findById(id),
        ReminderRow(
          id: id,
          type: ReminderType.water,
          ruleKind: ReminderRuleKind.interval,
          intervalMinutes: 60,
          activeFromMinute: 8 * 60,
          activeToMinute: 22 * 60,
          enabled: true,
          quietDuringFocus: true,
        ),
      );
    });

    test('a daily custom reminder keeps its title and time, with no interval or active hours', () async {
      final id = await dao.insertReminder(_daily(type: ReminderType.custom, title: 'Standup'));

      final row = await dao.findById(id);

      expect(row?.title, 'Standup');
      expect(row?.dailyAtMinute, 23 * 60 + 30);
      expect(row?.intervalMinutes, isNull);
      expect(row?.activeFromMinute, isNull);
    });

    test('a missing id reads as null and cannot be enabled or deleted', () async {
      expect(await dao.findById(42), isNull);
      expect(await dao.setEnabled(42, enabled: false), isFalse);
      expect(await dao.deleteReminder(42), isFalse);
    });

    test('watchAll emits reminders in creation order and follows every change', () async {
      final emitted = <List<ReminderType>>[];
      final subscription = dao.watchAll().listen((rows) => emitted.add([for (final row in rows) row.type]));
      addTearDown(subscription.cancel);

      await pumpEventQueue();
      final waterId = await dao.insertReminder(_water());
      await pumpEventQueue();
      await dao.insertReminder(_daily(type: ReminderType.bedtime));
      await pumpEventQueue();
      await dao.deleteReminder(waterId);
      await pumpEventQueue();

      expect(emitted, [
        <ReminderType>[],
        [ReminderType.water],
        [ReminderType.water, ReminderType.bedtime],
        [ReminderType.bedtime],
      ]);
    });

    test('setEnabled and updateReminder change only that reminder', () async {
      final waterId = await dao.insertReminder(_water());
      final bedtimeId = await dao.insertReminder(_daily(type: ReminderType.bedtime));
      final water = await dao.findById(waterId);

      expect(await dao.setEnabled(waterId, enabled: false), isTrue);
      expect(await dao.updateReminder(water!.copyWith(intervalMinutes: const Value(45), enabled: false)), isTrue);

      expect((await dao.findById(waterId))?.intervalMinutes, 45);
      expect((await dao.findById(waterId))?.enabled, isFalse);
      expect((await dao.findById(bedtimeId))?.enabled, isTrue);
    });

    group('rejects a reminder that', () {
      final invalid = <String, RemindersTableCompanion>{
        'is custom without a title': _daily(type: ReminderType.custom),
        'has an interval rule without minutes': _water(intervalMinutes: const Value(null)),
        'has an interval rule with a daily time': _water(dailyAtMinute: const Value(600)),
        'has a daily rule with an interval': _daily(type: ReminderType.bedtime, intervalMinutes: const Value(30)),
        'has a daily rule without a time': _daily(type: ReminderType.bedtime, dailyAtMinute: const Value(null)),
        'repeats every 0 minutes': _water(intervalMinutes: const Value(0)),
        'repeats less than once a day': _water(intervalMinutes: const Value(1441)),
        'fires at minute 1440': _daily(type: ReminderType.bedtime, dailyAtMinute: const Value(1440)),
        'has a negative active hour': _water(activeFromMinute: const Value(-1)),
        'has only the start of its active hours': _water(activeToMinute: const Value(null)),
        'has only the end of its active hours': _water(activeFromMinute: const Value(null)),
        'has active hours that start and end at the same minute': _water(activeToMinute: const Value(8 * 60)),
      };
      for (final entry in invalid.entries) {
        test(entry.key, () async {
          await expectLater(dao.insertReminder(entry.value), _failsCheck);
          expect(await database.select(database.remindersTable).get(), isEmpty);
        });
      }

      test('has an empty title', () async {
        await expectLater(dao.insertReminder(_daily(type: ReminderType.custom, title: '')), throwsA(isA<InvalidDataException>()));
      });
    });

    test('active hours may run past midnight, and may be left out for all day', () async {
      final overnight = await dao.insertReminder(_water(activeFromMinute: const Value(22 * 60), activeToMinute: const Value(6 * 60)));
      final allDay = await dao.insertReminder(_water(activeFromMinute: const Value(null), activeToMinute: const Value(null)));

      expect((await dao.findById(overnight))?.activeToMinute, 6 * 60);
      expect((await dao.findById(allDay))?.activeFromMinute, isNull);
    });

    test('deleting a reminder deletes its logs and no other', () async {
      final waterId = await dao.insertReminder(_water());
      final bedtimeId = await dao.insertReminder(_daily(type: ReminderType.bedtime));
      await dao.logFired(waterId, _firedAt);
      await dao.logFired(bedtimeId, _firedAt);

      await dao.deleteReminder(waterId);

      expect([for (final log in await database.select(database.reminderLogsTable).get()) log.reminderId], [bedtimeId]);
    });
  });

  group('reminder logs', () {
    late int reminderId;

    setUp(() async => reminderId = await dao.insertReminder(_water()));

    test('a fired log is unresolved until it gets an outcome', () async {
      final logId = await dao.logFired(reminderId, _firedAt);
      final resolvedAt = _firedAt.add(const Duration(seconds: 20));

      expect((await _log(database, logId)).outcome, isNull);
      expect(await dao.resolveLog(logId, ReminderOutcome.done, resolvedAt), isTrue);

      final log = await _log(database, logId);
      expect(log.outcome, ReminderOutcome.done);
      expect(log.resolvedAt, resolvedAt);
    });

    test('a resolved log keeps its first outcome', () async {
      final logId = await dao.logFired(reminderId, _firedAt);
      await dao.resolveLog(logId, ReminderOutcome.missed, _firedAt.add(const Duration(minutes: 2)));

      expect(await dao.resolveLog(logId, ReminderOutcome.done, _firedAt.add(const Duration(minutes: 3))), isFalse);
      expect((await _log(database, logId)).outcome, ReminderOutcome.missed);
    });

    test('resolving a missing log changes nothing', () async {
      expect(await dao.resolveLog(42, ReminderOutcome.skipped, _firedAt), isFalse);
    });

    test('unresolved logs come oldest first with their reminder, and resolved ones are left out', () async {
      final bedtimeId = await dao.insertReminder(_daily(type: ReminderType.bedtime));
      final late = await dao.logFired(bedtimeId, _firedAt.add(const Duration(minutes: 1)));
      final early = await _insertLog(database, reminderId, '2026-12-09T12:00:00.000 +09:00');
      await dao.resolveLog(await dao.logFired(reminderId, _firedAt), ReminderOutcome.done, _firedAt);

      final logs = await dao.findUnresolvedLogs();

      expect([for (final (log, reminder) in logs) (log.id, reminder.type)], [(early, ReminderType.water), (late, ReminderType.bedtime)]);
    });

    test('missLogsOutside closes only unresolved logs outside the open time', () async {
      final openUntil = _firedAt.add(const Duration(minutes: 2));
      final atStart = await dao.logFired(reminderId, _firedAt);
      final inside = await dao.logFired(reminderId, _firedAt.add(const Duration(milliseconds: 1)));
      final atEnd = await dao.logFired(reminderId, openUntil);
      final ahead = await dao.logFired(reminderId, openUntil.add(const Duration(milliseconds: 1)));
      final done = await dao.logFired(reminderId, _firedAt.subtract(const Duration(hours: 1)));
      await dao.resolveLog(done, ReminderOutcome.done, _firedAt);

      await dao.missLogsOutside(openAfter: _firedAt, openUntil: openUntil, resolvedAt: openUntil);

      final outcomes = {for (final log in await database.select(database.reminderLogsTable).get()) log.id: log.outcome};
      expect(outcomes, {atStart: ReminderOutcome.missed, inside: null, atEnd: null, ahead: ReminderOutcome.missed, done: ReminderOutcome.done});
    });

    test('a log for a missing reminder is rejected', () async {
      await expectLater(dao.logFired(reminderId + 1, _firedAt), throwsA(_sqliteError('FOREIGN KEY constraint failed')));
    });

    test('an outcome without its time, or a time without an outcome, is rejected', () async {
      await expectLater(
        database
            .into(database.reminderLogsTable)
            .insert(
              ReminderLogsTableCompanion.insert(reminderId: reminderId, firedAt: _firedAt, outcome: const Value(ReminderOutcome.done)),
            ),
        _failsCheck,
      );
      await expectLater(
        database.into(database.reminderLogsTable).insert(ReminderLogsTableCompanion.insert(reminderId: reminderId, firedAt: _firedAt, resolvedAt: Value(_firedAt))),
        _failsCheck,
      );
    });

    test('watchLogs keeps logs from the start up to, not including, the end, in time order', () async {
      final from = DateTime.utc(2026, 12, 9);
      final to = DateTime.utc(2026, 12, 10);
      final late = await dao.logFired(reminderId, DateTime.utc(2026, 12, 9, 23, 59, 59, 999));
      final early = await dao.logFired(reminderId, from);
      await dao.logFired(reminderId, to);
      await dao.logFired(reminderId, from.subtract(const Duration(milliseconds: 1)));

      final logs = await dao.watchLogs(from: from, to: to).first;

      expect([for (final log in logs) log.id], [early, late]);
    });

    test('watchLogs compares instants, not the stored text, when logs carry different UTC offsets', () async {
      // 08:30 at +09:00 is 23:30 UTC the day before; as text it sorts inside the UTC day.
      await database.customStatement("INSERT INTO reminder_logs (reminder_id, fired_at) VALUES ($reminderId, '2026-12-09T08:30:00.000 +09:00')");
      await database.customStatement("INSERT INTO reminder_logs (reminder_id, fired_at) VALUES ($reminderId, '2026-12-09T20:00:00.000 -05:00')");

      final logs = await dao.watchLogs(from: DateTime.utc(2026, 12, 9), to: DateTime.utc(2026, 12, 10)).first;

      expect(logs, isEmpty);
    });

    test('watchLogs orders logs by instant when they carry different UTC offsets', () async {
      final oneUtc = await _insertLog(database, reminderId, '2026-12-09T10:00:00.000 +09:00');
      final twoUtc = await _insertLog(database, reminderId, '2026-12-09T02:00:00.000Z');
      final midnightUtc = await _insertLog(database, reminderId, '2026-12-09T03:00:00.000 +03:00');

      final logs = await dao.watchLogs(from: DateTime.utc(2026, 12, 9), to: DateTime.utc(2026, 12, 10)).first;

      expect([for (final log in logs) log.id], [midnightUtc, oneUtc, twoUtc]);
    });
  });
}

Future<int> _insertLog(GDDatabase database, int reminderId, String firedAt) =>
    database.customInsert('INSERT INTO reminder_logs (reminder_id, fired_at) VALUES (?, ?)', variables: [Variable.withInt(reminderId), Variable.withString(firedAt)]);

final Matcher _failsCheck = throwsA(_sqliteError('CHECK constraint failed'));

// SqliteException comes from package:sqlite3, which the app does not depend on directly.
Matcher _sqliteError(String message) => predicate<Object>((error) => error.toString().contains(message), 'a SQLite error containing "$message"');

Future<ReminderLogRow> _log(GDDatabase database, int id) => (database.select(database.reminderLogsTable)..where((row) => row.id.equals(id))).getSingle();

RemindersTableCompanion _water({
  Value<int?> activeFromMinute = const Value(8 * 60),
  Value<int?> activeToMinute = const Value(22 * 60),
  Value<int?> dailyAtMinute = const Value.absent(),
  Value<int?> intervalMinutes = const Value(60),
}) => RemindersTableCompanion.insert(
  type: ReminderType.water,
  ruleKind: ReminderRuleKind.interval,
  intervalMinutes: intervalMinutes,
  dailyAtMinute: dailyAtMinute,
  activeFromMinute: activeFromMinute,
  activeToMinute: activeToMinute,
);

RemindersTableCompanion _daily({
  required ReminderType type,
  Value<int?> dailyAtMinute = const Value(23 * 60 + 30),
  Value<int?> intervalMinutes = const Value.absent(),
  String? title,
}) => RemindersTableCompanion.insert(
  type: type,
  title: Value(title),
  ruleKind: ReminderRuleKind.daily,
  intervalMinutes: intervalMinutes,
  dailyAtMinute: dailyAtMinute,
);
