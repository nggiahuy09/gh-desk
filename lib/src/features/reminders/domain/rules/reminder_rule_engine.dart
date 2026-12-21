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
    if (hours == null) return tick;

    // A closed-hours tick is still pending if its deferred opening has not passed.
    if (intervals > 1 && !hours.containsMinute(_minuteOfDay(after))) {
      final previousTick = tick.subtract(interval);
      if (!hours.containsMinute(_minuteOfDay(previousTick))) {
        final deferred = _nextOpening(previousTick, hours);
        if (deferred.isAfter(after) && deferred.isBefore(tick)) return deferred;
      }
    }

    return hours.containsMinute(_minuteOfDay(tick)) ? tick : _nextOpening(tick, hours);
  }

  static DateTime _nextOpening(DateTime closedAt, ReminderActiveHours hours) {
    const minute = Duration(minutes: 1);
    final lastMinuteBoundary = closedAt.subtract(
      Duration(
        seconds: closedAt.second,
        milliseconds: closedAt.millisecond,
        microseconds: closedAt.microsecond,
      ),
    );

    // Follow elapsed minutes so a repeated local hour can open the window again.
    for (var candidate = lastMinuteBoundary.add(minute); ; candidate = candidate.add(minute)) {
      if (hours.containsMinute(_minuteOfDay(candidate))) return candidate;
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
