import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../../../di/di.dart';
import 'gd_foreground_status.dart';

// Work that runs as long as the foreground service does. Messages reach the UI only while it is alive, so anything it must not miss is stored first.
abstract interface class GDForegroundJob {
  void start(void Function(Object message) sendToUi);

  Future<void> stop();
}

final class GDForegroundTaskHandler extends TaskHandler {
  GDForegroundTaskHandler(this._jobs);

  final List<GDForegroundJob> _jobs;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    for (final job in _jobs) {
      job.start(FlutterForegroundTask.sendDataToMain);
    }
    FlutterForegroundTask.sendDataToMain(GDForegroundStatus.running.taskMessage);
  }

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  void onNotificationButtonPressed(String id) {
    if (id == 'stop') unawaited(FlutterForegroundTask.stopService());
  }

  // Android destroys this engine once the future completes, so the database closes first.
  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    FlutterForegroundTask.sendDataToMain(GDForegroundStatus.stopped.taskMessage);
    await Future.wait(_jobs.map((job) => job.stop()));
    await getIt.reset();
  }
}
