import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/base/gateway/database/tables/reminders_table.dart' as storage;
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/reminders/data/datasources/reminder_local_datasrc.dart';
import 'package:gh_deck/src/features/reminders/data/repositories/reminder_repo_impl.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_active_hours.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_rule.dart';
import 'package:gh_deck/src/features/reminders/domain/repositories/reminder_repo.dart';
import 'package:gh_deck/src/features/reminders/domain/rules/reminder_schedule.dart';

import '../../../../../helpers/log_capture.dart';

void main() {
  late GDDatabase database;
  late ReminderRepository repository;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    getIt.registerSingleton(ReminderLocalDatasource(database));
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
    expect(reminders.map((reminder) => reminder.type), [ReminderType.water, ReminderType.eyeBreak]);
    expect(reminders.map((reminder) => reminder.rule), [IntervalReminderRule(60), IntervalReminderRule(20)]);

    for (final reminder in reminders) {
      expect((await repository.delete(reminder.id)).getRight().toNullable(), isTrue);
    }
    expect((await ReminderRepositoryImpl().watchAll().first).getRight().toNullable(), isEmpty);
  });

  test('seeding keeps an existing preset and creates the missing one', () async {
    final id = await database.remindersDao.insertReminder(
      RemindersTableCompanion.insert(
        type: storage.ReminderType.water,
        ruleKind: storage.ReminderRuleKind.interval,
        intervalMinutes: const Value(45),
        enabled: const Value(false),
      ),
    );

    final reminders = (await repository.watchAll().first).getRight().toNullable()!;
    expect(reminders.map((reminder) => reminder.type), [ReminderType.water, ReminderType.eyeBreak]);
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
