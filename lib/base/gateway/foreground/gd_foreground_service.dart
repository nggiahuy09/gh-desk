import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import 'gd_foreground_task.dart';

final class GDForegroundService {
  Future<bool> get isRunning async => Platform.isAndroid && await FlutterForegroundTask.isRunningService;

  Future<void> start({required String notificationText, required String channelName, required String stopLabel}) async {
    if (!Platform.isAndroid || await isRunning) return;

    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'gh_deck_background',
        channelName: channelName,
      ),
      iosNotificationOptions: const IOSNotificationOptions(showNotification: false),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        allowWakeLock: false,
      ),
    );

    final result = await FlutterForegroundTask.startService(
      serviceId: 310,
      notificationTitle: 'GH Deck',
      notificationText: notificationText,
      notificationButtons: [NotificationButton(id: 'stop', text: stopLabel)],
      notificationInitialRoute: '/',
      callback: startGDForegroundTask,
    );
    if (result case ServiceRequestFailure(:final error)) throw StateError('Foreground service start failed: $error');
  }

  Future<void> stop() async {
    if (!await isRunning) return;

    final result = await FlutterForegroundTask.stopService();
    if (result case ServiceRequestFailure(:final error)) throw StateError('Foreground service stop failed: $error');
  }
}
