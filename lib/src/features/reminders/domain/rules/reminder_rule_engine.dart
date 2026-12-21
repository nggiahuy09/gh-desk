import '../entities/reminder_active_hours.dart';
import '../entities/reminder_entity.dart';
import '../entities/reminder_rule.dart';

abstract final class ReminderRuleEngine {
  // A first interval starts at after. Later intervals keep the cadence of intervalAnchor, typically the last firing time. The result is always strictly after after.
  static DateTime? nextFire(ReminderEntity reminder, {required DateTime after, DateTime? intervalAnchor}) {
    if (!reminder.isEnabled) return null;
    final hours = reminder.activeHours;

    return switch (reminder.rule) {
      IntervalReminderRule(:final intervalMinutes) => _nextInterval(after, intervalAnchor ?? after, Duration(minutes: intervalMinutes), hours),
      DailyReminderRule(:final minuteOfDay) => _nextDaily(after, minuteOfDay, hours),
    };
  }

  static DateTime _nextInterval(DateTime after, DateTime anchor, Duration interval, ReminderActiveHours? hours) {
    final elapsed = after.difference(anchor);
    final intervals = elapsed.isNegative ? 1 : elapsed.inMicroseconds ~/ interval.inMicroseconds + 1;
    final tick = (after.isUtc ? anchor.toUtc() : anchor.toLocal()).add(interval * intervals);
    if (hours == null || hours.containsMinute(_minuteOfDay(tick))) return tick;

    // A tick in closed hours is deferred to the next opening.
    var dayOffset = _minuteOfDay(tick) < hours.fromMinute ? 0 : 1;
    while (true) {
      final opening = _atMinute(tick, hours.fromMinute, dayOffset: dayOffset);
      if (opening.isAfter(tick) && hours.containsMinute(_minuteOfDay(opening))) return opening;
      dayOffset++;
    }
  }

  static DateTime? _nextDaily(DateTime after, int minuteOfDay, ReminderActiveHours? hours) {
    if (hours != null && !hours.containsMinute(minuteOfDay)) return null;

    // Use calendar dates so a daily time stays fixed when the UTC offset changes.
    for (var dayOffset = 0; ; dayOffset++) {
      final candidate = _atMinute(after, minuteOfDay, dayOffset: dayOffset);
      if (candidate.isAfter(after) && _minuteOfDay(candidate) == minuteOfDay) return candidate;
    }
  }

  static DateTime _atMinute(DateTime reference, int minute, {required int dayOffset}) {
    final constructor = reference.isUtc ? DateTime.utc : DateTime.new;
    return constructor(reference.year, reference.month, reference.day + dayOffset, minute ~/ 60, minute % 60);
  }

  static int _minuteOfDay(DateTime instant) => instant.hour * 60 + instant.minute;
}
