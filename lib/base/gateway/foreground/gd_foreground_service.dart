import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../../bootstrap/foreground_bootstrap.dart';
import 'gd_foreground_status.dart';

final class GDForegroundService {
  Future<bool> get isRunning async => Platform.isAndroid && await FlutterForegroundTask.isRunningService;

  Stream<GDForegroundStatus> watchStatus() {
    if (!Platform.isAndroid) return Stream.value(GDForegroundStatus.unsupported);

    return Stream.multi((controller) => _ForegroundStatusSubscription(this, controller).start());
  }

  // What the service's jobs send, for as long as this stream is listened to; nothing sent before that arrives.
  Stream<Object> watchMessages() {
    if (!Platform.isAndroid) return const Stream.empty();

    return Stream.multi((controller) {
      FlutterForegroundTask.addTaskDataCallback(controller.add);
      controller.onCancel = () => FlutterForegroundTask.removeTaskDataCallback(controller.add);
    });
  }

  static void initializeStatusPort() {
    if (Platform.isAndroid) FlutterForegroundTask.initCommunicationPort();
  }

  Future<void> start({required String notificationText, required String channelName, required String stopLabel}) async {
    if (!Platform.isAndroid) return;

    final buttons = [NotificationButton(id: 'stop', text: stopLabel)];
    if (!await isRunning) {
      FlutterForegroundTask.init(
        androidNotificationOptions: AndroidNotificationOptions(
          channelId: 'gh_deck_background',
          channelName: channelName,
        ),
        iosNotificationOptions: const IOSNotificationOptions(showNotification: false),
        // The CPU stays awake (allowWakeLock, on by default): with the screen off, Dart timers stop while the phone sleeps.
        // autoRunOnBoot starts the service again after a reboot unless it was stopped through stop() or its notification.
        foregroundTaskOptions: ForegroundTaskOptions(eventAction: ForegroundTaskEventAction.nothing(), autoRunOnBoot: true),
      );

      final result = await FlutterForegroundTask.startService(
        serviceId: 310,
        notificationTitle: 'GH Deck',
        notificationText: notificationText,
        notificationButtons: buttons,
        notificationInitialRoute: '/',
        callback: startGDForegroundTask,
      );
      if (result is ServiceRequestSuccess) return;
      // Android may have started it in the meantime, after a reboot for example.
      if (result case ServiceRequestFailure(:final error) when !await isRunning) throw StateError('Foreground service start failed: $error');
    }

    // A service Android started by itself shows the text it was last given, which may be in another language.
    final result = await FlutterForegroundTask.updateService(notificationText: notificationText, notificationButtons: buttons);
    if (result case ServiceRequestFailure(:final error)) throw StateError('Foreground service update failed: $error');
  }

  Future<void> stop() async {
    if (!await isRunning) return;

    final result = await FlutterForegroundTask.stopService();
    if (result case ServiceRequestFailure(:final error)) throw StateError('Foreground service stop failed: $error');
  }
}

final class _ForegroundStatusSubscription {
  _ForegroundStatusSubscription(this._service, this._controller);

  final GDForegroundService _service;
  final MultiStreamController<GDForegroundStatus> _controller;
  late final AppLifecycleListener _lifecycle;
  int _revision = 0;

  void start() {
    FlutterForegroundTask.addTaskDataCallback(_onTaskData);
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _controller.onCancel = _dispose;
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final request = ++_revision;
    try {
      final running = await _service.isRunning;
      if (request == _revision && !_controller.isClosed) {
        _controller.add(running ? GDForegroundStatus.running : GDForegroundStatus.stopped);
      }
    } on Object catch (error, stackTrace) {
      if (request == _revision && !_controller.isClosed) _controller.addError(error, stackTrace);
    }
  }

  void _onTaskData(Object data) {
    if (GDForegroundStatus.fromTaskMessage(data) == null) return;
    unawaited(_refresh());
  }

  void _dispose() {
    _revision++;
    _lifecycle.dispose();
    FlutterForegroundTask.removeTaskDataCallback(_onTaskData);
  }
}
