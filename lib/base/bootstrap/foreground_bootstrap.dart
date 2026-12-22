import 'dart:ui';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:logging/logging.dart';

import '../../di/injection.dart';
import '../../src/features/reminders/background/reminder_scheduler_job.dart';
import '../gateway/foreground/gd_foreground_task.dart';
import '../logging/gd_logging.dart';

final _log = Logger('Foreground');

// The service runs in its own Flutter engine, so nothing set up by bootstrap exists here.
@pragma('vm:entry-point')
void startGDForegroundTask() {
  GDLogging.init();
  PlatformDispatcher.instance.onError = _reportUncaughtError;
  GDInjection.inject();
  FlutterForegroundTask.setTaskHandler(GDForegroundTaskHandler([ReminderSchedulerJob()]));
}

bool _reportUncaughtError(Object error, StackTrace stack) {
  _log.severe('Uncaught error in the foreground service', error, stack);
  return true; // Handled: the engine won't report it again.
}
