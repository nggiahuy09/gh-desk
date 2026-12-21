import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_active_hours.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_rule.dart';

void main() {
  test('interval lengths match the stored range of 1 through 1440 minutes', () {
    expect(IntervalReminderRule(1).intervalMinutes, 1);
    expect(IntervalReminderRule(1440).intervalMinutes, 1440);
    expect(() => IntervalReminderRule(0), throwsRangeError);
    expect(() => IntervalReminderRule(1441), throwsRangeError);
  });

  test('daily times match the stored range of 0 through 1439 minutes', () {
    expect(DailyReminderRule(0).minuteOfDay, 0);
    expect(DailyReminderRule(1439).minuteOfDay, 1439);
    expect(() => DailyReminderRule(-1), throwsRangeError);
    expect(() => DailyReminderRule(1440), throwsRangeError);
  });

  test('active hours reject invalid endpoints and empty windows', () {
    expect(() => ReminderActiveHours(fromMinute: -1, toMinute: 480), throwsRangeError);
    expect(() => ReminderActiveHours(fromMinute: 480, toMinute: 1440), throwsRangeError);
    expect(() => ReminderActiveHours(fromMinute: 480, toMinute: 480), throwsArgumentError);
  });

  test('active hours include the opening minute and exclude the closing minute', () {
    final daytime = ReminderActiveHours(fromMinute: 480, toMinute: 1020);
    expect(daytime.containsMinute(479), isFalse);
    expect(daytime.containsMinute(480), isTrue);
    expect(daytime.containsMinute(1019), isTrue);
    expect(daytime.containsMinute(1020), isFalse);

    final overnight = ReminderActiveHours(fromMinute: 1320, toMinute: 360);
    expect(overnight.containsMinute(1319), isFalse);
    expect(overnight.containsMinute(1320), isTrue);
    expect(overnight.containsMinute(1439), isTrue);
    expect(overnight.containsMinute(0), isTrue);
    expect(overnight.containsMinute(359), isTrue);
    expect(overnight.containsMinute(360), isFalse);
    expect(overnight.containsMinute(-1), isFalse);
    expect(overnight.containsMinute(1440), isFalse);
  });

  test('a custom reminder requires a non-empty title and built-ins allow a null title', () {
    final rule = IntervalReminderRule(20);
    expect(() => ReminderEntity(rule: rule, type: ReminderType.custom, id: 1), throwsArgumentError);
    expect(() => ReminderEntity(rule: rule, type: ReminderType.custom, id: 1, title: ''), throwsArgumentError);
    expect(ReminderEntity(rule: rule, type: ReminderType.custom, id: 1, title: 'Stretch').title, 'Stretch');
    expect(ReminderEntity(rule: rule, type: ReminderType.eyeBreak, id: 1).title, isNull);
  });

  test('reminders with the same configuration compare by value', () {
    expect(
      ReminderEntity(
        rule: IntervalReminderRule(20),
        type: ReminderType.eyeBreak,
        id: 1,
        activeHours: ReminderActiveHours(fromMinute: 480, toMinute: 1020),
      ),
      ReminderEntity(
        rule: IntervalReminderRule(20),
        type: ReminderType.eyeBreak,
        id: 1,
        activeHours: ReminderActiveHours(fromMinute: 480, toMinute: 1020),
      ),
    );
  });
}
