import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_active_hours.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_rule.dart';
import 'package:gh_deck/src/features/reminders/domain/rules/reminder_schedule.dart';

DateTime _at(int hour, [int minute = 0, int second = 0]) => DateTime(2026, 12, 22, hour, minute, second);

ReminderEntity _interval(int minutes, {ReminderActiveHours? activeHours, bool isEnabled = true}) =>
    ReminderEntity(rule: IntervalReminderRule(minutes), type: ReminderType.water, id: 1, activeHours: activeHours, isEnabled: isEnabled);

ReminderEntity _daily(int minuteOfDay) => ReminderEntity(rule: DailyReminderRule(minuteOfDay), type: ReminderType.bedtime, id: 2);

ReminderSchedule _schedule(ReminderEntity reminder, DateTime now) => ReminderSchedule.empty.check([reminder], now).next;

// A check one minute after the last one, unless the test says otherwise.
extension on ReminderSchedule {
  ({List<int> dueIds, ReminderSchedule next}) check(List<ReminderEntity> reminders, DateTime now, {DateTime? lastCheckAt}) =>
      advance(reminders, lastCheckAt: lastCheckAt ?? now.subtract(const Duration(minutes: 1)), now: now);
}

void main() {
  test('a new interval counts from when it is first seen and keeps its cadence when it fires a little late', () {
    final water = _interval(60);
    final first = _schedule(water, _at(9, 10));
    expect(first.nextDueAt, _at(10, 10));

    final early = first.check([water], _at(10, 9, 59));
    expect(early.dueIds, isEmpty);
    expect(early.next, first);

    final late = first.check([water], _at(10, 12));
    expect(late.dueIds, [1]);
    expect(late.next.entries[1], ReminderScheduleEntry(anchor: _at(10, 10), dueAt: _at(11, 10)));
  });

  test('a firing missed for longer than the limit is skipped and the cadence stays', () {
    final water = _interval(60);
    final schedule = _schedule(water, _at(9, 10));

    expect(schedule.check([water], _at(10, 15)).dueIds, [1]);
    final missed = schedule.check([water], _at(10, 15, 1));
    expect(missed.dueIds, isEmpty);
    expect(missed.next.nextDueAt, _at(11, 10));
    expect(schedule.check([water], _at(13, 30)).next.nextDueAt, _at(14, 10));
  });

  test('a firing deferred to the opening of the active hours stays due there on every check', () {
    final water = _interval(
      60,
      activeHours: ReminderActiveHours(fromMinute: 8 * 60, toMinute: 22 * 60),
    );
    final night = ReminderSchedule({1: ReminderScheduleEntry(anchor: _at(5, 30), dueAt: _at(8))});

    expect(night.check([water], _at(7, 59)).next, night);
    final opened = night.check([water], _at(8));
    expect(opened.dueIds, [1]);
    expect(opened.next.nextDueAt, _at(9));
  });

  test('a late firing stays silent once the active hours have closed', () {
    final water = _interval(
      60,
      activeHours: ReminderActiveHours(fromMinute: 8 * 60, toMinute: 22 * 60),
    );
    final evening = ReminderSchedule({1: ReminderScheduleEntry(anchor: _at(20, 58), dueAt: _at(21, 58))});

    expect(evening.check([water], _at(21, 59)).dueIds, [1]);
    final closed = evening.check([water], _at(22, 2));
    expect(closed.dueIds, isEmpty);
    expect(closed.next.nextDueAt, DateTime(2026, 12, 23, 8));
  });

  test('a check looks back to the last one that succeeded, up to the lateness limit', () {
    final daily = _daily(10 * 60 + 1);
    final after = ReminderSchedule.empty.check([daily], _at(10, 2), lastCheckAt: _at(10));
    expect(after.dueIds, [2]);
    expect(after.next.nextDueAt, DateTime(2026, 12, 23, 10, 1));

    expect(ReminderSchedule.empty.check([daily], _at(10, 5, 59), lastCheckAt: _at(9)).dueIds, [2]);
    expect(ReminderSchedule.empty.check([daily], _at(10, 6), lastCheckAt: _at(9)).dueIds, isEmpty);
    expect(ReminderSchedule.empty.check([daily], _at(10, 1, 40), lastCheckAt: _at(10, 1, 1)).dueIds, isEmpty);
  });

  test('an edited reminder does not fire at its old time', () {
    final schedule = _schedule(_daily(22 * 60), _at(21));

    final edited = schedule.check([_daily(23 * 60)], _at(22));
    expect(edited.dueIds, isEmpty);
    expect(edited.next.nextDueAt, _at(23));
  });

  test('a daily time that came since the last check fires for a new or edited reminder, and one already past does not', () {
    final tomorrow = DateTime(2026, 12, 23, 9, 1);
    final created = ReminderSchedule.empty.check([_daily(9 * 60 + 1)], _at(9, 1));
    expect(created.dueIds, [2]);
    expect(created.next.nextDueAt, tomorrow);
    expect(created.next.check([_daily(9 * 60 + 1)], _at(9, 1, 30)).dueIds, isEmpty);

    final edited = _schedule(_daily(22 * 60), _at(8)).check([_daily(9 * 60 + 1)], _at(9, 1));
    expect(edited.dueIds, [2]);

    final past = ReminderSchedule.empty.check([_daily(9 * 60 + 1)], _at(9, 2));
    expect(past.dueIds, isEmpty);
    expect(past.next.nextDueAt, tomorrow);
  });

  test('switching off or deleting drops the entry, and switching on again starts a full interval', () {
    final schedule = _schedule(_interval(60), _at(9));

    final off = schedule.check([_interval(60, isEnabled: false)], _at(9, 30)).next;
    expect(off, ReminderSchedule.empty);
    expect(off.nextDueAt, isNull);
    final deleted = schedule.check(const [], _at(10));
    expect(deleted.dueIds, isEmpty);
    expect(deleted.next, ReminderSchedule.empty);
    expect(off.check([_interval(60)], _at(9, 40)).next.nextDueAt, _at(10, 40));
  });

  test('a clock set back a little does not fire twice, and set back far starts again', () {
    final bedtime = _daily(22 * 60);
    final fired = _schedule(bedtime, _at(21)).check([bedtime], _at(22));
    expect(fired.dueIds, [2]);

    final corrected = fired.next.check([bedtime], _at(21, 59, 58));
    expect(corrected.dueIds, isEmpty);
    expect(corrected.next.nextDueAt, DateTime(2026, 12, 23, 22));

    final water = _interval(60);
    final future = ReminderSchedule({1: ReminderScheduleEntry(anchor: DateTime(2030), dueAt: DateTime(2030, 1, 1, 1))});
    expect(future.check([water], _at(9)).next.nextDueAt, _at(10));
  });

  group('a snoozed reminder', () {
    final water = _interval(60);
    final snoozed = ReminderSchedule({1: ReminderScheduleEntry(anchor: _at(10), dueAt: _at(11), snoozedUntil: _at(10, 11))});

    test('fires again once when the snooze ends, and the regular cadence stays', () {
      expect(snoozed.nextDueAt, _at(10, 11));
      final early = snoozed.check([water], _at(10, 10, 59));
      expect(early.dueIds, isEmpty);
      expect(early.next, snoozed);

      final again = snoozed.check([water], _at(10, 11));
      expect(again.dueIds, [1]);
      expect(again.next.entries[1], ReminderScheduleEntry(anchor: _at(10), dueAt: _at(11)));
      expect(again.next.check([water], _at(10, 12)).dueIds, isEmpty);
    });

    test('is dropped when the snooze is seen too late, or the reminder is switched off', () {
      final late = snoozed.check([water], _at(10, 16, 1));
      expect(late.dueIds, isEmpty);
      expect(late.next.nextDueAt, _at(11));

      final off = snoozed.check([_interval(60, isEnabled: false)], _at(10, 11));
      expect(off.dueIds, isEmpty);
      expect(off.next, ReminderSchedule.empty);
    });

    test('fires once when its next regular time comes first', () {
      final often = _interval(5);
      final schedule = ReminderSchedule({1: ReminderScheduleEntry(anchor: _at(10), dueAt: _at(10, 5), snoozedUntil: _at(10, 11))});

      final regular = schedule.check([often], _at(10, 5));
      expect(regular.dueIds, [1]);
      expect(regular.next.entries[1]?.snoozedUntil, isNull);
      expect(regular.next.nextDueAt, _at(10, 10));
    });

    test('still fires after its active hours have closed', () {
      final daytime = _interval(
        60,
        activeHours: ReminderActiveHours(fromMinute: 8 * 60, toMinute: 10 * 60 + 5),
      );

      expect(snoozed.check([daytime], _at(10, 11)).dueIds, [1]);
    });
  });

  test('nextDueAt is the earliest entry', () {
    final next = ReminderSchedule.empty.check([_interval(60), _daily(9 * 60 + 30)], _at(9)).next;
    expect(next.entries.keys, [1, 2]);
    expect(next.nextDueAt, _at(9, 30));
  });
}
