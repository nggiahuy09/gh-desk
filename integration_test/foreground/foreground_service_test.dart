import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/foreground/gd_foreground_service.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android foreground service starts and stops', (tester) async {
    final service = GDForegroundService();
    addTearDown(service.stop);

    await service.start(channelName: 'Background service', notificationText: 'GH Deck is running', stopLabel: 'Stop');
    expect(await service.isRunning, isTrue);

    await service.start(channelName: 'Background service', notificationText: 'GH Deck is running', stopLabel: 'Stop');
    expect(await service.isRunning, isTrue);

    await service.stop();
    expect(await service.isRunning, isFalse);
  }, skip: !Platform.isAndroid);
}
