import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/reminders/background/reminder_scheduler_job.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_firing_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_rule.dart';
import 'package:gh_deck/src/features/reminders/domain/repositories/reminder_repo.dart';
import 'package:gh_deck/src/features/reminders/domain/rules/reminder_schedule.dart';
import 'package:logging/logging.dart';

import '../../../../helpers/log_capture.dart';

final _start = DateTime(2026, 12, 22, 9, 0, 20, 0, 500);

final class _FakeReminderRepository extends Fake implements ReminderRepository {
  List<ReminderEntity> reminders = [_interval(1, 20)];
  ReminderSchedule schedule = ReminderSchedule.empty;
  GDException? failure;
  Completer<void>? pendingRead;
  ReminderSchedule? savedByOtherEngine;
  int reads = 0;
  int writes = 0;
  int _lastLogId = 0;

  @override
  Stream<Either<GDException, List<ReminderEntity>>> watchAll() async* {
    reads++;
    await pendingRead?.future;
    final failure = this.failure;
    yield failure == null ? Right(reminders) : Left(failure);
  }

  @override
  Future<Either<GDException, ReminderSchedule>> readSchedule() async => Right(schedule);

  @override
  Future<Either<GDException, List<ReminderFiringEntity>?>> recordFirings(
    List<int> reminderIds, {
    required ReminderSchedule current,
    required ReminderSchedule next,
    required DateTime firedAt,
  }) async {
    if (savedByOtherEngine case final saved?) {
      schedule = saved;
      savedByOtherEngine = null;
      return const Right(null);
    }
    writes++;
    schedule = next;
    return Right([for (final id in reminderIds) ReminderFiringEntity(firedAt: firedAt, logId: ++_lastLogId, reminderId: id)]);
  }
}

ReminderEntity _interval(int id, int minutes) => ReminderEntity(rule: IntervalReminderRule(minutes), type: ReminderType.water, id: id);

void main() {
  late _FakeReminderRepository repository;
  late List<Object> messages;

  setUp(() {
    repository = _FakeReminderRepository();
    messages = [];
    getIt.registerSingleton<ReminderRepository>(repository);
  });

  tearDown(getIt.reset);

  // Each message as its reminder id and the time the UI got it.
  void onMessage(Object message) => messages.add(((message as Map)['reminderId'], clock.now().difference(_start).inMinutes));

  test('fires on time, sends the event and writes only when the schedule changes', () {
    fakeAsync((async) {
      final sent = <Object>[];
      ReminderSchedulerJob().start(sent.add);
      async.elapse(const Duration(minutes: 20) - const Duration(milliseconds: 1));
      expect(sent, isEmpty);
      expect(repository.writes, 1);

      async.elapse(const Duration(milliseconds: 5));
      expect(sent, hasLength(1));
      final message = sent.single as Map<String, Object>;
      expect(message, {'event': ReminderSchedulerJob.firedEvent, 'logId': 1, 'reminderId': 1, 'firedAtMillis': isA<int>()});
      expect(DateTime.fromMillisecondsSinceEpoch(message['firedAtMillis']! as int).difference(_start).inSeconds, 20 * 60);

      async.elapse(const Duration(minutes: 40));
      expect(sent, hasLength(3));
      expect(repository.writes, 4);
    }, initialTime: _start);
  });

  test('fires a reminder the other engine saved for the next minute', () {
    fakeAsync((async) {
      ReminderSchedulerJob().start(onMessage);
      async.elapse(const Duration(seconds: 10));
      repository.reminders = [ReminderEntity(rule: DailyReminderRule(9 * 60 + 1), type: ReminderType.custom, id: 7, title: 'Stretch')];
      async.elapse(const Duration(seconds: 29));
      expect(messages, isEmpty);
      async.elapse(const Duration(seconds: 2));
      expect(messages, [(7, 0)]);
      expect(repository.schedule.nextDueAt, DateTime(2026, 12, 23, 9, 1));
    }, initialTime: _start);
  });

  test('a restarted job keeps the cadence of the stored schedule', () {
    fakeAsync((async) {
      final job = ReminderSchedulerJob()..start(onMessage);
      async.elapse(const Duration(minutes: 15));
      unawaited(job.stop());
      async.elapse(const Duration(minutes: 3));
      expect(messages, isEmpty);

      ReminderSchedulerJob().start(onMessage);
      async.elapse(const Duration(minutes: 3));
      expect(messages, [(1, 20)]);
    }, initialTime: _start);
  });

  test('a check beaten by another engine runs again at once and still fires what that one missed', () {
    fakeAsync((async) {
      final dueAt = _start;
      final anchor = dueAt.subtract(const Duration(minutes: 20));
      repository
        ..reminders = [_interval(1, 20), _interval(2, 30)]
        ..schedule = ReminderSchedule({1: ReminderScheduleEntry(anchor: anchor, dueAt: dueAt)})
        ..savedByOtherEngine = ReminderSchedule({
          1: ReminderScheduleEntry(anchor: anchor, dueAt: dueAt),
          2: ReminderScheduleEntry(anchor: dueAt, dueAt: dueAt.add(const Duration(minutes: 30))),
        });

      ReminderSchedulerJob().start(onMessage);
      async.flushMicrotasks();

      expect(messages, [(1, 0)]);
      expect(repository.schedule.entries[1]?.dueAt, dueAt.add(const Duration(minutes: 20)));
    }, initialTime: _start);
  });

  test('a failed check is logged and tried again at the next minute', () {
    fakeAsync((async) {
      final records = captureLogs();
      repository.failure = GDUnknownException(StateError('locked'), StackTrace.empty);
      ReminderSchedulerJob().start(onMessage);
      async.flushMicrotasks();
      expect(records.where((record) => record.level == Level.WARNING), hasLength(1));
      expect(repository.schedule, ReminderSchedule.empty);

      repository.failure = null;
      async.elapse(const Duration(seconds: 41));
      expect(repository.reads, 2);
      expect(repository.schedule.entries.keys, [1]);
    }, initialTime: _start);
  });

  test('a reminder saved for a minute whose check failed fires at the next one', () {
    fakeAsync((async) {
      ReminderSchedulerJob().start(onMessage);
      async.elapse(const Duration(seconds: 10));
      repository
        ..reminders = [ReminderEntity(rule: DailyReminderRule(9 * 60 + 1), type: ReminderType.custom, id: 7, title: 'Stretch')]
        ..failure = GDUnknownException(StateError('locked'), StackTrace.empty);
      async.elapse(const Duration(seconds: 31));
      expect(repository.reads, 2);
      expect(messages, isEmpty);

      repository.failure = null;
      async.elapse(const Duration(minutes: 1));
      expect(messages, [(7, 1)]);
    }, initialTime: _start);
  });

  test('stop waits for the check under way and nothing runs after it', () {
    fakeAsync((async) {
      final pending = repository.pendingRead = Completer<void>();
      final job = ReminderSchedulerJob()..start(onMessage);
      async.flushMicrotasks();
      var isStopped = false;
      unawaited(job.stop().then((_) => isStopped = true));
      async.flushMicrotasks();
      expect(isStopped, isFalse);

      pending.complete();
      async.elapse(const Duration(hours: 1));
      expect(isStopped, isTrue);
      expect(repository.reads, 1);
      expect(async.pendingTimers, isEmpty);
    }, initialTime: _start);
  });
}
