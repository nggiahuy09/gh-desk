import 'dart:async';
import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/base/gateway/foreground/gd_foreground_service.dart';
import 'package:gh_deck/base/gateway/foreground/gd_foreground_status.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/di/injection.dart';
import 'package:gh_deck/src/features/reminders/background/reminder_scheduler_job.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_rule.dart';
import 'package:gh_deck/src/features/reminders/domain/repositories/reminder_repo.dart';
import 'package:gh_deck/src/shared/foreground/presentation/blocs/foreground_status_bloc.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android foreground service starts and stops', (tester) async {
    final service = GDForegroundService();
    GDForegroundService.initializeStatusPort();
    await service.stop();

    final statusBloc = ForegroundStatusBloc();
    addTearDown(statusBloc.close);
    addTearDown(service.stop);
    await statusBloc.stream.firstWhere((status) => status == GDForegroundStatus.stopped);
    final running = expectLater(statusBloc.stream, emits(GDForegroundStatus.running));

    await service.start(channelName: 'Background service', notificationText: 'GH Deck is running', stopLabel: 'Stop');
    expect(await service.isRunning, isTrue);
    await running;

    await service.start(channelName: 'Background service', notificationText: 'GH Deck is running', stopLabel: 'Stop');
    expect(await service.isRunning, isTrue);

    final statuses = StreamIterator(service.watchStatus());
    addTearDown(statuses.cancel);
    expect(await statuses.moveNext(), isTrue);
    expect(statuses.current, GDForegroundStatus.running);

    FlutterForegroundTask.sendDataToMain(GDForegroundStatus.stopped.taskMessage);
    expect(await statuses.moveNext(), isTrue);
    expect(statuses.current, GDForegroundStatus.running);
    await statuses.cancel();

    final stopped = expectLater(statusBloc.stream, emits(GDForegroundStatus.stopped));
    await service.stop();
    expect(await service.isRunning, isFalse);
    await stopped;
  }, skip: !Platform.isAndroid);

  testWidgets('the service fires a reminder written by the UI engine and keeps its cadence across a restart', (tester) async {
    final service = GDForegroundService();
    GDForegroundService.initializeStatusPort();
    await service.stop();

    GDInjection.inject();
    addTearDown(getIt.reset);
    final repository = getIt.get<ReminderRepository>();
    final reminder = ReminderEntity(rule: IntervalReminderRule(1), type: ReminderType.custom, id: 0, title: 'Integration test');
    final id = (await repository.insert(reminder)).getRight().toNullable()!;
    addTearDown(() => repository.delete(id));
    addTearDown(service.stop);

    final messages = StreamController<Map<Object?, Object?>>();
    void onData(Object data) {
      if (data is Map<Object?, Object?> && data['event'] == ReminderSchedulerJob.firedEvent && data['reminderId'] == id) messages.add(data);
    }

    FlutterForegroundTask.addTaskDataCallback(onData);
    addTearDown(() => FlutterForegroundTask.removeTaskDataCallback(onData));
    final firings = StreamIterator(messages.stream);
    addTearDown(firings.cancel);

    await service.start(channelName: 'Background service', notificationText: 'GH Deck is running', stopLabel: 'Stop');
    expect(await firings.moveNext().timeout(const Duration(seconds: 80)), isTrue);
    final firstAt = DateTime.fromMillisecondsSinceEpoch(firings.current['firedAtMillis']! as int);
    final dueAt = (await repository.readSchedule()).getRight().toNullable()!.entries[id]!.dueAt;

    final database = getIt.get<GDDatabase>();
    final logs = await (database.select(database.reminderLogsTable)..where((row) => row.reminderId.equals(id))).get();
    expect(logs.map((log) => log.id), [firings.current['logId']]);

    await service.stop();
    await Future<void>.delayed(const Duration(seconds: 15));
    await service.start(channelName: 'Background service', notificationText: 'GH Deck is running', stopLabel: 'Stop');
    expect(await firings.moveNext().timeout(const Duration(seconds: 80)), isTrue);
    final secondAt = DateTime.fromMillisecondsSinceEpoch(firings.current['firedAtMillis']! as int);
    expect(secondAt.difference(dueAt).inSeconds, 0);
    expect(secondAt.difference(firstAt).inSeconds, inInclusiveRange(59, 61));
  }, skip: !Platform.isAndroid);
}
