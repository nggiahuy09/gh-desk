import 'dart:async';

import 'package:clock/clock.dart';
import 'package:logging/logging.dart';

import '../../../../base/gateway/foreground/gd_foreground_task.dart';
import '../../../../di/di.dart';
import '../domain/entities/reminder_firing_entity.dart';
import '../domain/repositories/reminder_repo.dart';
import '../domain/usecases/fire_due_reminders_uc.dart';

// Fires reminders from the foreground service. It wakes at the next due time and at every whole minute: the minute wake picks up
// reminders edited in the UI's engine, whose database changes do not reach this one, and a changed clock or time zone.
final class ReminderSchedulerJob implements GDForegroundJob {
  final FireDueRemindersUseCase _fireDueReminders = FireDueRemindersUseCase(getIt.get<ReminderRepository>());

  static Map<String, Object> _messageOf(ReminderFiringEntity firing) => {
    'event': firedEvent,
    'logId': firing.logId,
    'reminderId': firing.reminderId,
    'firedAtMillis': firing.firedAt.millisecondsSinceEpoch,
  };

  static const firedEvent = 'gh_deck.reminders.fired';

  static const _checkInterval = Duration(minutes: 1);

  static final _log = Logger('Reminders');

  Future<void> _step = Future.value();
  late DateTime _lastCheckAt;
  Timer? _timer;
  bool _isStopped = false;

  @override
  void start(void Function(Object message) sendToUi) {
    _log.info('Reminder scheduler started');
    _lastCheckAt = clock.now().subtract(_checkInterval);
    _step = _run(sendToUi);
  }

  @override
  Future<void> stop() async {
    _isStopped = true;
    _timer?.cancel();
    await _step;
    _log.info('Reminder scheduler stopped');
  }

  Future<void> _run(void Function(Object message) sendToUi) async {
    final now = clock.now();
    final result = await _fireDueReminders.execute(FireDueRemindersInput(lastCheckAt: _lastCheckAt, now: now));
    final nextDueAt = result.fold(
      (failure) {
        _log.warning('Reminder check failed, trying again at the next minute', failure);
        return null;
      },
      (output) {
        _lastCheckAt = now;
        for (final firing in output.firings) {
          _log.info('Reminder ${firing.reminderId} fired (log ${firing.logId})');
          sendToUi.call(_messageOf(firing));
        }
        return output.nextDueAt;
      },
    );
    if (_isStopped) return;
    _timer = Timer(_delayUntil(nextDueAt), () => _step = _run(sendToUi));
  }

  Duration _delayUntil(DateTime? dueAt) {
    final now = clock.now();
    final nextMinute = _checkInterval - Duration(seconds: now.second, milliseconds: now.millisecond, microseconds: now.microsecond);
    final untilDue = dueAt?.difference(now) ?? nextMinute;
    final delay = untilDue < nextMinute ? untilDue : nextMinute;
    // Timers drop the microseconds, so one more millisecond keeps the wake from landing just before the due time.
    return delay.isNegative ? Duration.zero : delay + const Duration(milliseconds: 1);
  }
}
