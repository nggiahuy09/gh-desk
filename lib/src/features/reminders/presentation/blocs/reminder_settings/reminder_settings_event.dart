part of 'reminder_settings_bloc.dart';

@immutable
sealed class ReminderSettingsEvent {
  const ReminderSettingsEvent();
}

final class _ReminderSettingsWatchEvent extends ReminderSettingsEvent {
  const _ReminderSettingsWatchEvent();
}

sealed class ReminderSettingsChangeEvent extends ReminderSettingsEvent {
  const ReminderSettingsChangeEvent(this.id);

  final int id;
}

final class ReminderSettingsToggleEvent extends ReminderSettingsChangeEvent {
  const ReminderSettingsToggleEvent(super.id, {required this.isEnabled});

  final bool isEnabled;
}

final class ReminderSettingsIntervalEvent extends ReminderSettingsChangeEvent {
  const ReminderSettingsIntervalEvent({required int id, required this.minutes}) : super(id);

  final int minutes;
}

final class ReminderSettingsDailyTimeEvent extends ReminderSettingsChangeEvent {
  const ReminderSettingsDailyTimeEvent({required int id, required this.minuteOfDay}) : super(id);

  final int minuteOfDay;
}

final class ReminderSettingsAllDayEvent extends ReminderSettingsChangeEvent {
  const ReminderSettingsAllDayEvent(super.id);
}

final class ReminderSettingsActiveHoursEvent extends ReminderSettingsChangeEvent {
  const ReminderSettingsActiveHoursEvent({required int id, required this.fromMinute, required this.toMinute}) : super(id);

  final int fromMinute;
  final int toMinute;
}
