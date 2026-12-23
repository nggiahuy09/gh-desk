import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/fired_reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/presentation/blocs/reminder_card/reminder_card_bloc.dart';
import 'package:gh_deck/src/features/water/domain/repositories/water_repo.dart';
import 'package:logging/logging.dart';

import '../../../../../../helpers/fake_clock_repo.dart';
import '../../../../../../helpers/fake_reminder_repo.dart';
import '../../../../../../helpers/fake_water_repo.dart';
import '../../../../../../helpers/log_capture.dart';

final _failure = GDUnknownException(StateError('locked'), StackTrace.empty);

void main() {
  late FakeClockRepository clock;
  late FakeReminderRepository reminders;

  setUp(() {
    clock = FakeClockRepository();
    reminders = FakeReminderRepository();
    registerClockRepository(clock);
    registerReminderRepository(reminders);
    registerWaterRepository(FakeWaterRepository(logs: const []));
  });

  test('shows a firing the service reports, and closes it as missed exactly when its time is over', () {
    _run((async, bloc) {
      expect(bloc.state, const ReminderCardHiddenState());

      final logId = reminders.fire(ReminderType.eyeBreak, designNow);
      async.flushMicrotasks();
      expect(bloc.state, isA<ReminderCardShownState>());
      expect(bloc.state.fired?.logId, logId);

      async.elapse(FiredReminderEntity.answerWindow - const Duration(milliseconds: 1));
      expect(bloc.state.fired?.logId, logId);
      async.elapse(const Duration(milliseconds: 2));
      expect(bloc.state, const ReminderCardHiddenState());
      expect(reminders.outcomes, {logId: 'missed'});
    });
  });

  test('finds a firing it was not told about at the next minute', () {
    _run((async, bloc) {
      final logId = reminders.fire(ReminderType.water, designNow, isReported: false);
      async.flushMicrotasks();
      expect(bloc.state.fired, isNull);

      clock.tick(designNow);
      async.flushMicrotasks();
      expect(bloc.state.fired?.logId, logId);
    });
  });

  test('done, skip and snooze are logged, and the next firing shows after each', () {
    _run((async, bloc) {
      final [done, skipped, snoozed] = [
        for (final type in const [ReminderType.eyeBreak, ReminderType.standUp, ReminderType.bedtime]) reminders.fire(type, designNow),
      ];
      async.flushMicrotasks();

      bloc.add(ReminderCardAnswerEvent(ReminderAnswer.done, done));
      async.flushMicrotasks();
      expect(bloc.state.fired?.logId, skipped);
      bloc.add(ReminderCardAnswerEvent(ReminderAnswer.skipped, skipped));
      async.flushMicrotasks();
      expect(bloc.state.fired?.logId, snoozed);
      bloc.add(ReminderCardSnoozeEvent(snoozed));
      async.flushMicrotasks();

      expect(bloc.state, const ReminderCardHiddenState());
      expect(reminders.outcomes, {done: 'done', skipped: 'skipped', snoozed: 'snoozed'});
    });
  });

  test('a glass is logged once and answers the reminder, however often the button is tapped', () {
    _run((async, bloc) {
      final water = reminders.fire(ReminderType.water, designNow);
      reminders.fire(ReminderType.water, designNow);
      async.flushMicrotasks();

      bloc
        ..add(ReminderCardWaterEvent(logId: water, ml: 250))
        ..add(ReminderCardWaterEvent(logId: water, ml: 250));
      async.flushMicrotasks();

      expect(reminders.outcomes, {water: 'done'});
      expect(_loggedMl(async), 250);
    });
  });

  test('an answer that cannot be saved keeps the card and the glass is not counted; the next try is', () {
    final records = captureLogs();
    _run((async, bloc) {
      final water = reminders.fire(ReminderType.water, designNow);
      reminders.saveFailure = _failure;
      async.flushMicrotasks();

      bloc.add(ReminderCardWaterEvent(logId: water, ml: 500));
      async.flushMicrotasks();
      expect(bloc.state, isA<ReminderCardSaveErrorState>());
      expect(bloc.state.fired?.logId, water);
      expect(_loggedMl(async), 0);
      expect(records.where((record) => record.level == Level.SEVERE), hasLength(1));

      reminders.saveFailure = null;
      bloc.add(ReminderCardWaterEvent(logId: water, ml: 500));
      async.flushMicrotasks();
      expect(bloc.state, const ReminderCardHiddenState());
      expect(_loggedMl(async), 500);
    });
  });

  test('a failed check is logged once and keeps an open card, but never one just answered', () {
    final records = captureLogs();
    _run((async, bloc) {
      final logId = reminders.fire(ReminderType.eyeBreak, designNow);
      async.flushMicrotasks();
      reminders.readFailure = _failure;

      clock.tick(designNow);
      async.flushMicrotasks();
      expect(bloc.state.fired?.logId, logId);

      bloc.add(ReminderCardAnswerEvent(ReminderAnswer.done, logId));
      async.flushMicrotasks();
      expect(bloc.state, const ReminderCardHiddenState());
      expect(records.where((record) => record.message == 'Reminder check failed'), hasLength(1));
    });
  });

  test('closing the bloc stops the timer of an open card', () {
    fakeAsync((async) {
      final bloc = ReminderCardBloc();
      async.flushMicrotasks();
      reminders.fire(ReminderType.eyeBreak, designNow);
      async.flushMicrotasks();
      expect(async.pendingTimers, hasLength(1));

      unawaited(bloc.close());
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
    }, initialTime: designNow);
  });
}

void _run(void Function(FakeAsync async, ReminderCardBloc bloc) body) => fakeAsync((async) {
  final bloc = ReminderCardBloc();
  async.flushMicrotasks();
  body.call(async, bloc);
  unawaited(bloc.close());
  async.flushMicrotasks();
}, initialTime: designNow);

int? _loggedMl(FakeAsync async) {
  int? total;
  final subscription = getIt.get<WaterRepository>().watchTotalMl(from: DateTime(2026, 12, 8), to: DateTime(2026, 12, 9)).listen((result) => total = result.toNullable());
  async.flushMicrotasks();
  unawaited(subscription.cancel());
  return total;
}
