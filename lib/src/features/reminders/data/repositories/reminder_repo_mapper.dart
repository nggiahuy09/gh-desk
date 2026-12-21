import '../../../../../base/gateway/database/gd_database.dart';
import '../../../../../base/gateway/database/tables/reminders_table.dart' as storage;
import '../../domain/entities/reminder_active_hours.dart';
import '../../domain/entities/reminder_entity.dart';
import '../../domain/entities/reminder_rule.dart';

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
