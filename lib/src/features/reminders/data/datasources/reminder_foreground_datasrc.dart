import '../../background/reminder_scheduler_job.dart';

final class ReminderForegroundDatasource {
  const ReminderForegroundDatasource(this._messages);

  // Every message the foreground service sends, from any job.
  final Stream<Object> _messages;

  // The log id of each firing, as the scheduler reports it.
  Stream<int> watchFirings() => _messages.expand(
    (message) => switch (message) {
      {'event': ReminderSchedulerJob.firedEvent, 'logId': final int logId} => [logId],
      _ => const [],
    },
  );
}
