import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/base/gateway/database/tables/reminder_logs_table.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/reminders/data/datasources/reminder_foreground_datasrc.dart';
import 'package:gh_deck/src/features/reminders/data/datasources/reminder_local_datasrc.dart';
import 'package:gh_deck/src/features/reminders/data/repositories/reminder_repo_impl.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/fired_reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/repositories/reminder_repo.dart';
import 'package:gh_deck/src/features/reminders/domain/usecases/answer_reminder_uc.dart';
import 'package:gh_deck/src/features/reminders/domain/usecases/check_fired_reminders_uc.dart';
import 'package:gh_deck/src/features/reminders/domain/usecases/fire_due_reminders_uc.dart';
import 'package:gh_deck/src/features/reminders/domain/usecases/snooze_reminder_uc.dart';

// Of the seeded reminders, water (60 min) and eye break (20 min) are first seen here, so both fire an hour later.
final _start = DateTime(2026, 12, 22, 9);
final _bothFireAt = DateTime(2026, 12, 22, 10);

void main() {
  late GDDatabase database;
  late ReminderRepository repository;

  setUp(() async {
    database = GDDatabase(NativeDatabase.memory());
    getIt
      ..registerSingleton(ReminderLocalDatasource(database))
      ..registerSingleton(const ReminderForegroundDatasource(Stream.empty()));
    repository = ReminderRepositoryImpl();
    await _runScheduler(repository, _start);
  });

  tearDown(() async {
    await getIt.reset();
    await database.close();
  });

  test('nothing is shown while nothing has fired', () async => expect(await _shownAt(repository, _start), isNull));

  test('reminders that fire together are shown one after the other, each answer logged', () async {
    await _runScheduler(repository, _bothFireAt);
    final water = (await _shownAt(repository, _bothFireAt))!;
    expect(water.reminder.type, ReminderType.water);
    expect(water.closesAt, _bothFireAt.add(const Duration(minutes: 2)));

    expect(await _answerAt(repository, _bothFireAt, ReminderAnswer.done, water.logId), isTrue);
    final eyeBreak = (await _shownAt(repository, _bothFireAt))!;
    expect(eyeBreak.reminder.type, ReminderType.eyeBreak);

    expect(await _answerAt(repository, _bothFireAt, ReminderAnswer.skipped, eyeBreak.logId), isTrue);
    expect(await _shownAt(repository, _bothFireAt), isNull);
    expect(await _outcomes(database), [ReminderOutcome.done, ReminderOutcome.skipped]);
  });

  test('an unanswered reminder counts as missed after two minutes, and a late answer does not change that', () async {
    await _runScheduler(repository, _bothFireAt);
    final closesAt = _bothFireAt.add(const Duration(minutes: 2));
    final shown = (await _shownAt(repository, closesAt.subtract(const Duration(milliseconds: 1))))!;

    expect(await _shownAt(repository, closesAt), isNull);
    expect(await _answerAt(repository, closesAt, ReminderAnswer.done, shown.logId), isFalse);
    expect(await _outcomes(database), [ReminderOutcome.missed, ReminderOutcome.missed]);
  });

  test('a reminder logged before the clock was set back does not stay open', () async {
    await _runScheduler(repository, _bothFireAt);

    expect(await _shownAt(repository, _start), isNull);
    expect(await _outcomes(database), [ReminderOutcome.missed, ReminderOutcome.missed]);
  });

  test('a snoozed reminder fires again ten minutes later, once, as a new firing', () async {
    await _runScheduler(repository, _bothFireAt);
    final snoozedAt = _bothFireAt.add(const Duration(minutes: 1));
    final water = (await _shownAt(repository, snoozedAt))!;
    expect(await withClock(Clock.fixed(snoozedAt), () => SnoozeReminderUseCase(repository).execute(water.logId)).then((result) => result.getRight().toNullable()), isTrue);
    await _answerAt(repository, snoozedAt, ReminderAnswer.done, water.logId + 1);

    final againAt = snoozedAt.add(const Duration(minutes: 10));
    expect((await _runScheduler(repository, againAt.subtract(const Duration(seconds: 1)))).firings, isEmpty);
    expect((await _runScheduler(repository, againAt)).firings, hasLength(1));
    expect((await _runScheduler(repository, againAt.add(const Duration(minutes: 1)))).firings, isEmpty);

    final again = (await _shownAt(repository, againAt))!;
    expect(again.reminder.type, ReminderType.water);
    expect(again.logId, isNot(water.logId));
    expect(await _outcomes(database), [ReminderOutcome.snoozed, ReminderOutcome.done, null]);
  });
}

Future<FireDueRemindersOutput> _runScheduler(ReminderRepository repository, DateTime now) async => (await FireDueRemindersUseCase(
  repository,
).execute(FireDueRemindersInput(lastCheckAt: now.subtract(const Duration(minutes: 1)), now: now))).getRight().toNullable()!;

Future<FiredReminderEntity?> _shownAt(ReminderRepository repository, DateTime now) async => (await withClock(
  Clock.fixed(now),
  () => CheckFiredRemindersUseCase(repository).execute(null),
)).getOrElse((failure) => fail('Check failed: $failure'));

Future<bool?> _answerAt(ReminderRepository repository, DateTime now, ReminderAnswer answer, int logId) async =>
    (await withClock(Clock.fixed(now), () => AnswerReminderUseCase(repository).execute(AnswerReminderInput(answer, logId)))).getRight().toNullable();

Future<List<ReminderOutcome?>> _outcomes(GDDatabase database) async => [for (final log in await database.select(database.reminderLogsTable).get()) log.outcome];
