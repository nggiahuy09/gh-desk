import 'package:equatable/equatable.dart';

import '../entities/reminder_entity.dart';
import 'reminder_rule_engine.dart';

// When each enabled reminder fires next, by reminder id. Stored, so a restarted service keeps the cadence instead of starting every interval again.
final class ReminderSchedule with Equatable {
  const ReminderSchedule(this._entries);

  static const empty = ReminderSchedule({});

  final Map<int, ReminderScheduleEntry> _entries;

  static ReminderScheduleEntry? _entryOf(ReminderEntity reminder, {required DateTime anchor, required DateTime now, DateTime? snoozedUntil}) {
    // Counting from an anchor just ahead of now keeps a clock stepped back a little from firing the same time twice.
    final dueAt = ReminderRuleEngine.nextFire(reminder, after: anchor.isAfter(now) ? anchor : now, intervalAnchor: anchor);
    return dueAt == null ? null : ReminderScheduleEntry(anchor: anchor, dueAt: dueAt, snoozedUntil: snoozedUntil);
  }

  // The due time to fire for now, or null when there is none.
  static DateTime? _dueTimeOf(ReminderEntity reminder, ReminderScheduleEntry? entry, {required DateTime lastCheckAt, required DateTime now}) {
    // A firing seen late must not sound once the active hours have closed.
    if (reminder.activeHours?.containsMinute(now.hour * 60 + now.minute) == false) return null;
    if (entry != null && _isStillDue(reminder, entry, now)) return entry.dueAt;

    // Saved since the last check with a time that has come in between, such as a daily time set to the next minute.
    final after = entry == null || entry.anchor.isBefore(lastCheckAt) ? lastCheckAt : entry.anchor;
    final dueAt = ReminderRuleEngine.nextFire(reminder, after: after, intervalAnchor: entry?.anchor ?? now);
    return dueAt == null || dueAt.isAfter(now) ? null : dueAt;
  }

  // The rule is asked again because the reminder or the time zone may have changed since dueAt was stored.
  static bool _isStillDue(ReminderEntity reminder, ReminderScheduleEntry entry, DateTime now) {
    final lateness = now.difference(entry.dueAt);
    if (lateness.isNegative || lateness > maxLateness) return false;
    final expected = ReminderRuleEngine.nextFire(reminder, after: entry.dueAt.subtract(const Duration(microseconds: 1)), intervalAnchor: entry.anchor);
    return expected != null && expected.isAtSameMomentAs(entry.dueAt);
  }

  // Asked for by the user, so it fires even once the active hours have closed.
  static bool _isSnoozeDue(ReminderEntity reminder, DateTime snoozedUntil, DateTime now) {
    final lateness = now.difference(snoozedUntil);
    return reminder.isEnabled && !lateness.isNegative && lateness <= maxLateness;
  }

  // A due time seen later than this is skipped: it no longer matches the moment it was for.
  static const maxLateness = Duration(minutes: 5);

  static const snoozeDuration = Duration(minutes: 10);

  Map<int, ReminderScheduleEntry> get entries => Map.unmodifiable(_entries);

  DateTime? get nextDueAt =>
      _entries.values.expand((entry) => [entry.dueAt, ?entry.snoozedUntil]).fold(null, (first, dueAt) => first == null || dueAt.isBefore(first) ? dueAt : first);

  @override
  List<Object?> get props => [_entries];

  // lastCheckAt is the last time this ran and its result was saved, so a failed check in between loses nothing.
  ({List<int> dueIds, ReminderSchedule next}) advance(List<ReminderEntity> reminders, {required DateTime lastCheckAt, required DateTime now}) {
    final earliest = now.subtract(maxLateness);
    final checkedFrom = lastCheckAt.isBefore(earliest) ? earliest : lastCheckAt;
    final dueIds = <int>[];
    final next = <int, ReminderScheduleEntry>{};

    for (final reminder in reminders) {
      final stored = _entries[reminder.id];
      // An anchor far ahead means the clock was set back: start again rather than wait for that time to return.
      final entry = stored == null || stored.anchor.difference(now) > maxLateness ? null : stored;
      final dueAt = _dueTimeOf(reminder, entry, lastCheckAt: checkedFrom, now: now);
      final snoozedUntil = entry?.snoozedUntil;
      if (dueAt != null || (snoozedUntil != null && _isSnoozeDue(reminder, snoozedUntil, now))) dueIds.add(reminder.id);

      // A regular firing replaces a snooze still waiting; a snoozed one leaves the cadence as it was.
      final isSnoozeOver = dueAt != null || snoozedUntil == null || !snoozedUntil.isAfter(now);
      final following = _entryOf(reminder, anchor: dueAt ?? entry?.anchor ?? now, now: now, snoozedUntil: isSnoozeOver ? null : snoozedUntil);
      if (following != null) next[reminder.id] = following;
    }
    return (dueIds: dueIds, next: ReminderSchedule(next));
  }
}

final class ReminderScheduleEntry with Equatable {
  const ReminderScheduleEntry({required this.anchor, required this.dueAt, this.snoozedUntil});

  // Intervals count from here: the last time it fired, or when it was first scheduled.
  final DateTime anchor;
  final DateTime dueAt;
  // When a snoozed firing comes back, between two regular ones.
  final DateTime? snoozedUntil;

  @override
  List<Object?> get props => [anchor, dueAt, snoozedUntil];
}
