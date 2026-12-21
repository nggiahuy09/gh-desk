import 'dart:async';
import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/foreground/gd_foreground_service.dart';
import 'package:gh_deck/base/gateway/foreground/gd_foreground_status.dart';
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
}
