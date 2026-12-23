import 'dart:async';

import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../../base/extensions/bloc_extension.dart';
import '../../../../../../di/di.dart';
import '../../../../../shared/helpers/bloc/gd_event_transformers.dart';
import '../../../../clock/domain/entities/clock_precision_enum.dart';
import '../../../../clock/domain/repositories/clock_repo.dart';
import '../../../../clock/domain/usecases/watch_clock_uc.dart';
import '../../../../water/domain/repositories/water_repo.dart';
import '../../../domain/entities/fired_reminder_entity.dart';
import '../../../domain/repositories/reminder_repo.dart';
import '../../../domain/usecases/answer_reminder_uc.dart';
import '../../../domain/usecases/answer_water_reminder_uc.dart';
import '../../../domain/usecases/check_fired_reminders_uc.dart';
import '../../../domain/usecases/snooze_reminder_uc.dart';
import '../../../domain/usecases/watch_reminder_firings_uc.dart';

part 'reminder_card_event.dart';
part 'reminder_card_state.dart';

// The fired reminder waiting for an answer. It is read from the database when the service reports a firing, every minute and on
// every app resume, which also finds one that fired while the app was away, and when the card's time is over.
final class ReminderCardBloc extends Bloc<ReminderCardEvent, ReminderCardState> {
  ReminderCardBloc() : super(const ReminderCardHiddenState()) {
    on<_ReminderCardWatchEvent>(_watchEventHandler);
    on<_ReminderCardStepEvent>(_stepEventHandler, transformer: sequential());

    add(const _ReminderCardWatchEvent());
  }

  final _answerReminder = AnswerReminderUseCase(getIt.get<ReminderRepository>());
  final _answerWaterReminder = AnswerWaterReminderUseCase(getIt.get<ReminderRepository>(), getIt.get<WaterRepository>());
  final _checkFiredReminders = CheckFiredRemindersUseCase(getIt.get<ReminderRepository>());
  final _snoozeReminder = SnoozeReminderUseCase(getIt.get<ReminderRepository>());
  final _watchClock = WatchClockUseCase(getIt.get<ClockRepository>());
  final _watchFirings = WatchReminderFiringsUseCase(getIt.get<ReminderRepository>());

  static final _log = Logger('Reminders');

  Timer? _closeTimer;
  // Only the first failure of a run is logged: a failed check is tried again every minute.
  bool _isFailing = false;

  @override
  Future<void> close() {
    _closeTimer?.cancel();
    return super.close();
  }

  Future<void> _watchEventHandler(_ReminderCardWatchEvent event, Emitter<ReminderCardState> emit) => Future.wait([
    emit.onEach(_watchClock.execute(ClockPrecision.minute), onData: (_) => maybeAdd(const _ReminderCardCheckEvent())),
    emit.onEach(_watchFirings.execute(null), onData: (_) => maybeAdd(const _ReminderCardCheckEvent())),
  ]);

  Future<void> _stepEventHandler(_ReminderCardStepEvent event, Emitter<ReminderCardState> emit) async {
    final fired = state.fired;
    if (event is ReminderCardTapEvent) {
      if (fired == null || fired.logId != event.logId) return;

      final result = await switch (event) {
        ReminderCardAnswerEvent(:final answer, :final logId) => _answerReminder.execute(AnswerReminderInput(answer, logId)),
        ReminderCardSnoozeEvent(:final logId) => _snoozeReminder.execute(logId),
        ReminderCardWaterEvent(:final logId, :final ml) => _answerWaterReminder.execute(AnswerWaterReminderInput(logId: logId, ml: ml)),
      };
      final failure = result.getLeft().toNullable();
      if (failure != null) {
        _log.severe('Saving a reminder answer failed', failure.error, failure.stackTrace);
        return emit(ReminderCardSaveErrorState(fired: fired));
      }
    }

    // Answered just now, or out of time: not to be shown again even when the check fails.
    final isOver = event is ReminderCardTapEvent || fired == null || !clock.now().isBefore(fired.closesAt);
    final checked = await _checkFiredReminders.execute(null);
    // Closed meanwhile: a timer started now would never be cancelled.
    if (emit.isDone) return;

    checked.fold(
      (failure) {
        if (!_isFailing) _log.severe('Reminder check failed', failure.error, failure.stackTrace);
        _isFailing = true;
        if (isOver) emit(const ReminderCardHiddenState());
      },
      (next) {
        _isFailing = false;
        _closeTimer?.cancel();
        if (next == null) return emit(const ReminderCardHiddenState());

        // Timers drop the microseconds, so one more millisecond keeps the check from landing just before the end.
        _closeTimer = Timer(next.closesAt.difference(clock.now()) + const Duration(milliseconds: 1), () => maybeAdd(const _ReminderCardCheckEvent()));
        emit(ReminderCardShownState(fired: next));
      },
    );
  }
}
