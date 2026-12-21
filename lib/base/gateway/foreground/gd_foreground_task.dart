import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

@pragma('vm:entry-point')
void startGDForegroundTask() {
  FlutterForegroundTask.setTaskHandler(_GDForegroundTaskHandler());
}

final class _GDForegroundTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  void onNotificationButtonPressed(String id) {
    if (id == 'stop') unawaited(FlutterForegroundTask.stopService());
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}
}
