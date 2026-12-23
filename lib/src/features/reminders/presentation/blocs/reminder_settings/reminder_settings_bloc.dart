import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../../di/di.dart';
import '../../../../../shared/helpers/bloc/gd_event_transformers.dart';
import '../../../domain/entities/reminder_active_hours.dart';
import '../../../domain/entities/reminder_entity.dart';
import '../../../domain/entities/reminder_rule.dart';
import '../../../domain/repositories/reminder_repo.dart';
import '../../../domain/usecases/update_reminder_uc.dart';
import '../../../domain/usecases/watch_reminders_uc.dart';

part 'reminder_settings_event.dart';
part 'reminder_settings_state.dart';

// Settings › Reminders. A change emits nothing itself: the watched list follows the database, and the scheduler picks the
// change up at its next minute check.
final class ReminderSettingsBloc extends Bloc<ReminderSettingsEvent, ReminderSettingsState> {
  ReminderSettingsBloc() : super(const ReminderSettingsLoadingState()) {
    on<_ReminderSettingsWatchEvent>(_watchEventHandler);
    on<ReminderSettingsChangeEvent>(_changeEventHandler, transformer: sequential());

    add(const _ReminderSettingsWatchEvent());
  }

  final _updateReminder = UpdateReminderUseCase(getIt.get<ReminderRepository>());
  final _watchReminders = WatchRemindersUseCase(getIt.get<ReminderRepository>());

  static ReminderEntity _changed(ReminderEntity reminder, ReminderSettingsChangeEvent event) => switch (event) {
    ReminderSettingsToggleEvent(:final isEnabled) => reminder.withEnabled(isEnabled: isEnabled),
    ReminderSettingsIntervalEvent(:final minutes) => reminder.withRule(IntervalReminderRule(minutes)),
    ReminderSettingsDailyTimeEvent(:final minuteOfDay) => reminder.withRule(DailyReminderRule(minuteOfDay)),
    ReminderSettingsAllDayEvent() => reminder.withActiveHours(null),
    ReminderSettingsActiveHoursEvent(:final fromMinute, :final toMinute) => reminder.withActiveHours(ReminderActiveHours(fromMinute: fromMinute, toMinute: toMinute)),
  };

  static final _log = Logger('Reminders');

  Future<void> _watchEventHandler(_ReminderSettingsWatchEvent event, Emitter<ReminderSettingsState> emit) => emit.forEach(
    _watchReminders.execute(null),
    onData: (result) => result.fold(
      (failure) {
        _log.severe('Reminders failed to load', failure.error, failure.stackTrace);
        return ReminderSettingsLoadErrorState(reminders: state.reminders);
      },
      (reminders) => ReminderSettingsLoadedState(reminders: reminders),
    ),
  );

  Future<void> _changeEventHandler(ReminderSettingsChangeEvent event, Emitter<ReminderSettingsState> emit) async {
    final result = await _updateReminder.execute(UpdateReminderInput(event.id, (reminder) => _changed(reminder, event)));
    result.fold((failure) {
      _log.severe('Saving reminder ${event.id} failed', failure.error, failure.stackTrace);
      // Going back to the state before lets the same failure reach the listener again.
      final previous = state;
      emit(ReminderSettingsSaveErrorState(reminders: previous.reminders));
      emit(previous);
    }, (_) => _log.info('Reminder ${event.id} changed (${event.runtimeType})'));
  }
}
