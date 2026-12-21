import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_active_hours.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_rule.dart';
import 'package:gh_deck/src/features/reminders/domain/rules/reminder_rule_engine.dart';

void main() {
  test('disabled reminders have no next firing', () {
    final reminder = ReminderEntity(rule: IntervalReminderRule(20), type: ReminderType.eyeBreak, id: 1, isEnabled: false);
    expect(ReminderRuleEngine.nextFire(reminder, after: DateTime.utc(2026, 12, 21, 9)), isNull);
  });

  test('an interval without a previous firing starts from the supplied time', () {
    final reminder = _reminder(IntervalReminderRule(20));
    final now = DateTime.utc(2026, 12, 21, 23, 52, 17);
    expect(ReminderRuleEngine.nextFire(reminder, after: now), DateTime.utc(2026, 12, 22, 0, 12, 17));
  });

  test('missed interval ticks are skipped without shifting the cadence', () {
    final reminder = _reminder(IntervalReminderRule(20));
    final anchor = DateTime.utc(2026, 12, 21, 8);
    expect(
      ReminderRuleEngine.nextFire(reminder, after: DateTime.utc(2026, 12, 21, 9, 19, 59), intervalAnchor: anchor),
      DateTime.utc(2026, 12, 21, 9, 20),
    );
    expect(
      ReminderRuleEngine.nextFire(reminder, after: DateTime.utc(2026, 12, 21, 9, 20), intervalAnchor: anchor),
      DateTime.utc(2026, 12, 21, 9, 40),
    );
  });

  test('a deferred tick survives recalculation before the next opening', () {
    final reminder = _reminder(IntervalReminderRule(90), hours: ReminderActiveHours(fromMinute: 480, toMinute: 1020));
    final anchor = DateTime.utc(2026, 12, 20, 16);
    expect(
      ReminderRuleEngine.nextFire(reminder, after: DateTime.utc(2026, 12, 21, 7, 50), intervalAnchor: anchor),
      DateTime.utc(2026, 12, 21, 8),
    );
    expect(
      ReminderRuleEngine.nextFire(reminder, after: DateTime.utc(2026, 12, 21, 8), intervalAnchor: anchor),
      DateTime.utc(2026, 12, 21, 8, 30),
    );
  });

  final first145 = DateTime.utc(2026, 11, 1, 5, 45).toLocal();
  final second100 = DateTime.utc(2026, 11, 1, 6).toLocal();
  final hasRepeatedHour = first145.hour == 1 && second100.hour == 1 && first145.timeZoneOffset > second100.timeZoneOffset;

  test(
    'the repeated local hour can reopen a window on the same date',
    () {
      final reminder = _reminder(IntervalReminderRule(10), hours: ReminderActiveHours(fromMinute: 60, toMinute: 90));
      expect(ReminderRuleEngine.nextFire(reminder, after: first145), second100);
    },
    skip: hasRepeatedHour ? false : 'Run with TZ=America/New_York to exercise the repeated local hour.',
  );

  test('an interval due at the daytime closing boundary waits until the next opening', () {
    final reminder = _reminder(IntervalReminderRule(20), hours: ReminderActiveHours(fromMinute: 480, toMinute: 1020));
    expect(ReminderRuleEngine.nextFire(reminder, after: DateTime.utc(2026, 12, 31, 16, 40)), DateTime.utc(2027, 1, 1, 8));
    expect(ReminderRuleEngine.nextFire(reminder, after: DateTime.utc(2026, 12, 31, 7, 20)), DateTime.utc(2026, 12, 31, 8));
  });

  test('overnight intervals can fire past midnight and defer a tick at closing', () {
    final reminder = _reminder(IntervalReminderRule(20), hours: ReminderActiveHours(fromMinute: 1320, toMinute: 360));
    expect(ReminderRuleEngine.nextFire(reminder, after: DateTime.utc(2026, 12, 21, 23, 50)), DateTime.utc(2026, 12, 22, 0, 10));
    expect(ReminderRuleEngine.nextFire(reminder, after: DateTime.utc(2026, 12, 22, 5, 40)), DateTime.utc(2026, 12, 22, 22));
  });

  test('daily reminders use the calendar date and fire strictly after the reference', () {
    final reminder = _reminder(DailyReminderRule(0));
    expect(ReminderRuleEngine.nextFire(reminder, after: DateTime.utc(2026, 12, 31, 23, 59)), DateTime.utc(2027));
    expect(ReminderRuleEngine.nextFire(reminder, after: DateTime.utc(2027)), DateTime.utc(2027, 1, 2));
    expect(ReminderRuleEngine.nextFire(reminder, after: DateTime(2027)), DateTime(2027, 1, 2));
  });

  test('overnight hours accept both sides of midnight and reject the closing minute', () {
    final overnight = ReminderActiveHours(fromMinute: 1320, toMinute: 360);
    final after = DateTime.utc(2026, 12, 21, 21);
    expect(ReminderRuleEngine.nextFire(_reminder(DailyReminderRule(1320), hours: overnight), after: after), DateTime.utc(2026, 12, 21, 22));
    expect(ReminderRuleEngine.nextFire(_reminder(DailyReminderRule(0), hours: overnight), after: after), DateTime.utc(2026, 12, 22));
    expect(ReminderRuleEngine.nextFire(_reminder(DailyReminderRule(360), hours: overnight), after: after), isNull);
    expect(ReminderRuleEngine.nextFire(_reminder(DailyReminderRule(720), hours: overnight), after: after), isNull);
  });
}

ReminderEntity _reminder(ReminderRule rule, {ReminderActiveHours? hours}) => ReminderEntity(rule: rule, type: ReminderType.eyeBreak, id: 1, activeHours: hours);
