import '../../../../../base/gateway/database/gd_database.dart';
import '../../../../../base/gateway/database/tables/reminder_logs_table.dart';
import '../../../../../base/gateway/database/tables/reminders_table.dart' as storage;
import '../../domain/entities/fired_reminder_entity.dart';
import '../../domain/entities/reminder_active_hours.dart';
import '../../domain/entities/reminder_entity.dart';
import '../../domain/entities/reminder_rule.dart';
import '../../domain/rules/reminder_schedule.dart';
import '../datasources/reminder_local_datasrc.dart';

extension ReminderRowMapper on ReminderRow {
  ReminderEntity toDomain() {
    final from = activeFromMinute;
    final to = activeToMinute;

    return ReminderEntity(
      rule: switch (ruleKind) {
        storage.ReminderRuleKind.interval => IntervalReminderRule(ArgumentError.checkNotNull(intervalMinutes)),
        storage.ReminderRuleKind.daily => DailyReminderRule(ArgumentError.checkNotNull(dailyAtMinute)),
      },
      type: ReminderType.values.byName(type.name),
      id: id,
      activeHours: from == null || to == null ? null : ReminderActiveHours(fromMinute: from, toMinute: to),
      title: title,
      isEnabled: enabled,
      isQuietDuringFocus: quietDuringFocus,
    );
  }
}

extension ReminderEntityMapper on ReminderEntity {
  ReminderRow toRow() {
    final (ruleKind, intervalMinutes, dailyAtMinute) = switch (rule) {
      IntervalReminderRule(:final intervalMinutes) => (storage.ReminderRuleKind.interval, intervalMinutes, null),
      DailyReminderRule(:final minuteOfDay) => (storage.ReminderRuleKind.daily, null, minuteOfDay),
    };

    return ReminderRow(
      id: id,
      type: storage.ReminderType.values.byName(type.name),
      title: title,
      ruleKind: ruleKind,
      intervalMinutes: intervalMinutes,
      dailyAtMinute: dailyAtMinute,
      activeFromMinute: activeHours?.fromMinute,
      activeToMinute: activeHours?.toMinute,
      enabled: isEnabled,
      quietDuringFocus: isQuietDuringFocus,
    );
  }
}

extension ReminderLogMapper on (ReminderLogRow, ReminderRow) {
  FiredReminderEntity toDomain() => FiredReminderEntity(reminder: $2.toDomain(), firedAt: $1.firedAt, logId: $1.id);
}

extension ReminderAnswerMapper on ReminderAnswer {
  ReminderOutcome toOutcome() => switch (this) {
    ReminderAnswer.done => ReminderOutcome.done,
    ReminderAnswer.skipped => ReminderOutcome.skipped,
  };
}

extension ReminderScheduleTimesMapper on Map<int, ReminderScheduleTimes> {
  ReminderSchedule toDomain() =>
      ReminderSchedule(map((id, times) => MapEntry(id, ReminderScheduleEntry(anchor: times.anchor, dueAt: times.dueAt, snoozedUntil: times.snoozedUntil))));
}

extension ReminderScheduleMapper on ReminderSchedule {
  Map<int, ReminderScheduleTimes> toTimes() => entries.map((id, entry) => MapEntry(id, (anchor: entry.anchor, dueAt: entry.dueAt, snoozedUntil: entry.snoozedUntil)));
}
