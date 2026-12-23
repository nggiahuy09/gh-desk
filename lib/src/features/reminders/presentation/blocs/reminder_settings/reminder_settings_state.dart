part of 'reminder_settings_bloc.dart';

// Every state carries the reminders; they are empty until the first read succeeds.
@immutable
sealed class ReminderSettingsState with Equatable {
  const ReminderSettingsState({required List<ReminderEntity> reminders}) : _reminders = reminders;

  final List<ReminderEntity> _reminders;

  List<ReminderEntity> get reminders => List.unmodifiable(_reminders);

  @override
  List<Object?> get props => [_reminders];
}

final class ReminderSettingsLoadingState extends ReminderSettingsState {
  const ReminderSettingsLoadingState() : super(reminders: const []);
}

final class ReminderSettingsLoadedState extends ReminderSettingsState {
  const ReminderSettingsLoadedState({required super.reminders});
}

final class ReminderSettingsLoadErrorState extends ReminderSettingsState {
  const ReminderSettingsLoadErrorState({required super.reminders});
}

// A change was not saved. Only for a listener to show an error: the state before it follows at once.
final class ReminderSettingsSaveErrorState extends ReminderSettingsState {
  const ReminderSettingsSaveErrorState({required super.reminders});
}
