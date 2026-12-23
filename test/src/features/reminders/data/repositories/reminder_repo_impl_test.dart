import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/base/gateway/database/tables/reminder_logs_table.dart';
import 'package:gh_deck/base/gateway/database/tables/reminders_table.dart' as storage;
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/reminders/background/reminder_scheduler_job.dart';
import 'package:gh_deck/src/features/reminders/data/datasources/reminder_foreground_datasrc.dart';
import 'package:gh_deck/src/features/reminders/data/datasources/reminder_local_datasrc.dart';
import 'package:gh_deck/src/features/reminders/data/repositories/reminder_repo_impl.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/fired_reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_active_hours.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_rule.dart';
import 'package:gh_deck/src/features/reminders/domain/repositories/reminder_repo.dart';
import 'package:gh_deck/src/features/reminders/domain/rules/reminder_schedule.dart';

import '../../../../../helpers/log_capture.dart';

final _firedAt = DateTime(2026, 12, 22, 10);

// What the service may send: only the third is a firing.
const _messages = <Object>[
  'gh_deck.foreground.running',
  {'event': 'other', 'logId': 1},
  {'event': ReminderSchedulerJob.firedEvent, 'logId': 7, 'reminderId': 1, 'firedAtMillis': 0},
  {'event': ReminderSchedulerJob.firedEvent, 'logId': 'x'},
];

void main() {
  late GDDatabase database;
  late ReminderRepository repository;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    getIt
      ..registerSingleton(ReminderLocalDatasource(database))
      ..registerSingleton(ReminderForegroundDatasource(Stream.fromIterable(_messages)));
    repository = ReminderRepositoryImpl();
  });

  tearDown(() async {
    await getIt.reset();
    await database.close();
  });

  test('concurrent first reads seed once and deleted presets stay deleted for a new repository', () async {
    final snapshots = await Future.wait([repository.watchAll().first, repository.watchAll().first]);
    final reminders = snapshots.first.getRight().toNullable()!;
    expect(snapshots.last.getRight().toNullable(), reminders);
    final daytime = ReminderActiveHours(fromMinute: 8 * 60, toMinute: 22 * 60);
    expect(
      reminders.map((reminder) => (reminder.type, reminder.rule, reminder.activeHours, reminder.isEnabled)),
      [
        (ReminderType.water, IntervalReminderRule(60), daytime, true),
        (ReminderType.eyeBreak, IntervalReminderRule(20), daytime, true),
        (ReminderType.standUp, IntervalReminderRule(60), daytime, false),
        (ReminderType.bedtime, DailyReminderRule(23 * 60 + 30), null, true),
      ],
    );

    for (final reminder in reminders) {
      expect((await repository.delete(reminder.id)).getRight().toNullable(), isTrue);
    }
    expect((await ReminderRepositoryImpl().watchAll().first).getRight().toNullable(), isEmpty);
  });

  test('an install seeded by an earlier version gets only the presets added since', () async {
    await database.settingsDao.write('reminders.defaultsSeeded', true);

    final added = (await repository.watchAll().first).getRight().toNullable()!;
    expect(added.map((reminder) => reminder.type), [ReminderType.standUp, ReminderType.bedtime]);
    await repository.delete(added.first.id);
    expect((await ReminderRepositoryImpl().watchAll().first).getRight().toNullable()?.map((reminder) => reminder.type), [ReminderType.bedtime]);
  });

  test('seeding keeps an existing preset and creates the missing ones', () async {
    final id = await database.remindersDao.insertReminder(
      RemindersTableCompanion.insert(
        type: storage.ReminderType.water,
        ruleKind: storage.ReminderRuleKind.interval,
        intervalMinutes: const Value(45),
        enabled: const Value(false),
      ),
    );

    final reminders = (await repository.watchAll().first).getRight().toNullable()!;
    expect(reminders.map((reminder) => reminder.type), [ReminderType.water, ReminderType.eyeBreak, ReminderType.standUp, ReminderType.bedtime]);
    expect(reminders.first.id, id);
    expect(reminders.first.rule, IntervalReminderRule(45));
    expect(reminders.first.isEnabled, isFalse);
  });

  test('a custom reminder round-trips and can switch rules and clear its active hours', () async {
    final draft = ReminderEntity(
      rule: DailyReminderRule(23 * 60),
      type: ReminderType.custom,
      id: 0,
      activeHours: ReminderActiveHours(fromMinute: 22 * 60, toMinute: 6 * 60),
      title: 'Stretch',
      isQuietDuringFocus: false,
    );
    final id = (await repository.insert(draft)).getRight().toNullable()!;
    final saved = (await repository.findById(id)).getRight().toNullable()!;
    expect(saved.id, id);
    expect(saved.rule, draft.rule);
    expect(saved.type, draft.type);
    expect(saved.activeHours, draft.activeHours);
    expect(saved.title, draft.title);
    expect(saved.isEnabled, draft.isEnabled);
    expect(saved.isQuietDuringFocus, draft.isQuietDuringFocus);

    final updated = ReminderEntity(rule: IntervalReminderRule(30), type: ReminderType.custom, id: id, title: 'Move');
    expect((await repository.update(updated)).getRight().toNullable(), isTrue);
    expect((await repository.findById(id)).getRight().toNullable(), updated);
    expect((await repository.setEnabled(id, enabled: false)).getRight().toNullable(), isTrue);
    expect((await repository.findById(id)).getRight().toNullable()?.isEnabled, isFalse);
    expect((await repository.delete(id)).getRight().toNullable(), isTrue);
    expect((await repository.findById(id)).isRight(), isTrue);
    expect((await repository.findById(id)).getRight().toNullable(), isNull);
  });

  test('recording firings logs each existing reminder and stores the schedule for a new repository', () async {
    final id = (await repository.watchAll().first).getRight().toNullable()!.first.id;
    final firedAt = DateTime(2026, 12, 22, 10, 0, 0, 0, 7);
    final next = ReminderSchedule({id: ReminderScheduleEntry(anchor: firedAt, dueAt: firedAt.add(const Duration(hours: 1)))});
    expect((await repository.readSchedule()).getRight().toNullable(), ReminderSchedule.empty);

    final firings = (await repository.recordFirings([id, 999], current: ReminderSchedule.empty, next: next, firedAt: firedAt)).getRight().toNullable()!;
    expect(firings.map((firing) => (firing.reminderId, firing.firedAt)), [(id, firedAt)]);
    final log = await database.select(database.reminderLogsTable).getSingle();
    expect((log.id, log.reminderId, log.outcome), (firings.single.logId, id, null));
    expect(log.firedAt.isAtSameMomentAs(firedAt), isTrue);
    expect((await ReminderRepositoryImpl().readSchedule()).getRight().toNullable(), next);
  });

  test('two engines that read the same schedule fire a reminder once', () async {
    final id = (await repository.watchAll().first).getRight().toNullable()!.first.id;
    final firedAt = DateTime(2026, 12, 22, 10);
    final current = ReminderSchedule({id: ReminderScheduleEntry(anchor: firedAt.subtract(const Duration(hours: 1)), dueAt: firedAt)});
    final next = ReminderSchedule({id: ReminderScheduleEntry(anchor: firedAt, dueAt: firedAt.add(const Duration(hours: 1)))});
    await repository.recordFirings(const [], current: ReminderSchedule.empty, next: current, firedAt: firedAt);

    final results = await Future.wait([
      repository.recordFirings([id], current: current, next: next, firedAt: firedAt),
      ReminderRepositoryImpl().recordFirings([id], current: current, next: next, firedAt: firedAt),
    ]);

    expect(results.map((result) => result.getOrElse((_) => fail('Not saved'))?.length), [1, null]);
    expect(await database.select(database.reminderLogsTable).get(), hasLength(1));
    expect((await repository.readSchedule()).getRight().toNullable(), next);
  });

  test('a snooze is logged with the time it fires again, and cannot be answered twice', () async {
    final (:logId, :reminderId, :schedule) = await _fire(repository);
    final at = _firedAt.add(const Duration(minutes: 1));
    final until = at.add(const Duration(minutes: 10));

    expect((await repository.snooze(logId, at: at, until: until)).getRight().toNullable(), isTrue);
    final log = await database.select(database.reminderLogsTable).getSingle();
    expect(log.outcome, ReminderOutcome.snoozed);
    expect(log.resolvedAt?.isAtSameMomentAs(at), isTrue);
    final entry = schedule.entries[reminderId]!;
    final snoozed = ReminderSchedule({reminderId: ReminderScheduleEntry(anchor: entry.anchor, dueAt: entry.dueAt, snoozedUntil: until)});
    expect((await repository.readSchedule()).getRight().toNullable(), snoozed);

    expect((await repository.snooze(logId, at: at, until: until.add(const Duration(minutes: 1)))).getRight().toNullable(), isFalse);
    expect((await repository.answer(logId, ReminderAnswer.done, at)).getRight().toNullable(), isFalse);
    expect((await repository.readSchedule()).getRight().toNullable(), snoozed);
  });

  test('snoozing a reminder no longer scheduled only logs it, and an unknown log changes nothing', () async {
    final (:logId, reminderId: _, :schedule) = await _fire(repository);
    await repository.recordFirings(const [], current: schedule, next: ReminderSchedule.empty, firedAt: _firedAt);

    expect((await repository.snooze(logId, at: _firedAt, until: _firedAt)).getRight().toNullable(), isTrue);
    expect((await repository.snooze(999, at: _firedAt, until: _firedAt)).getRight().toNullable(), isFalse);
    expect((await repository.readSchedule()).getRight().toNullable(), ReminderSchedule.empty);
  });

  test('a snooze that cannot be stored leaves the firing unanswered', () async {
    final (:logId, reminderId: _, schedule: _) = await _fire(repository);
    await database.customStatement('ALTER TABLE settings RENAME TO settings_away');

    expect((await repository.snooze(logId, at: _firedAt, until: _firedAt)).isLeft(), isTrue);
    expect((await repository.findUnanswered()).getRight().toNullable()?.map((fired) => fired.logId), [logId]);
  });

  test("a firing is picked out of the service's messages", () async {
    expect((await repository.watchFirings().toList()).map((result) => result.getRight().toNullable()), [7]);
  });

  test('an unreadable schedule entry is left out and the others are kept', () async {
    final records = captureLogs();
    final time = DateTime(2026, 12, 22);
    await database.settingsDao.write('reminders.schedule', {
      '1': {'anchor': time.microsecondsSinceEpoch, 'dueAt': time.microsecondsSinceEpoch},
      '2': {'anchor': 'soon'},
      'x': 3,
    });
    expect((await repository.readSchedule()).getRight().toNullable()!.entries.keys, [1]);
    expect(records.where((record) => record.message.startsWith('Ignored unreadable entry')), hasLength(2));

    await database.settingsDao.write('reminders.schedule', [1]);
    expect((await repository.readSchedule()).getRight().toNullable(), ReminderSchedule.empty);
  });
}

// The seeded water reminder, just fired.
Future<({int logId, int reminderId, ReminderSchedule schedule})> _fire(ReminderRepository repository) async {
  final reminderId = (await repository.watchAll().first).getRight().toNullable()!.first.id;
  final schedule = ReminderSchedule({reminderId: ReminderScheduleEntry(anchor: _firedAt, dueAt: _firedAt.add(const Duration(hours: 1)))});
  final firings = await repository.recordFirings([reminderId], current: ReminderSchedule.empty, next: schedule, firedAt: _firedAt);
  return (logId: firings.getRight().toNullable()!.single.logId, reminderId: reminderId, schedule: schedule);
}
