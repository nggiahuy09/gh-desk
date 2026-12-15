import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/notification/gd_notification_service.dart';

import '../../../helpers/fake_notification_plugin.dart';

void main() {
  // Channel names follow the phone language, read from the platform dispatcher.
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(binding.platformDispatcher.clearLocalesTestValue);

  test('sets the plugin up once, with the status bar icon and every channel, on first use', () async {
    final plugin = FakeNotificationPlugin(isEnabled: true);
    final service = GDNotificationService(plugin);

    expect(await service.areEnabled(), isTrue);
    expect(await service.areEnabled(), isTrue);
    await service.show(channel: GDNotificationChannel.alerts, body: 'Body', title: 'Title', id: 1);

    expect(plugin.calls, [
      'initialize:ic_notification',
      'createNotificationChannel:alerts',
      'areNotificationsEnabled',
      'areNotificationsEnabled',
      'show:1',
    ]);
  });

  test('the alerts channel is high importance and named in the phone language', () async {
    binding.platformDispatcher.localesTestValue = [const Locale('vi')];
    final plugin = FakeNotificationPlugin();

    await GDNotificationService(plugin).areEnabled();

    final channel = plugin.channels.single;
    expect(channel.id, 'alerts');
    expect(channel.name, 'Cảnh báo');
    expect(channel.description, 'Cảnh báo từ GH Deck, như pin quá nóng hoặc đã sạc đầy.');
    expect(channel.importance, Importance.high);
  });

  test('a phone language the app lacks names the channel in English', () async {
    binding.platformDispatcher.localesTestValue = [const Locale('fr')];
    final plugin = FakeNotificationPlugin();

    await GDNotificationService(plugin).areEnabled();

    expect(plugin.channels.single.name, 'Alerts');
  });

  test('shows a notification on its channel with the given id, title and body', () async {
    final plugin = FakeNotificationPlugin();

    await GDNotificationService(plugin).show(channel: GDNotificationChannel.alerts, body: 'Battery at 46 °C', title: 'Battery hot', id: 7);

    final shown = plugin.shown.single;
    expect((shown.id, shown.title, shown.body), (7, 'Battery hot', 'Battery at 46 °C'));
    expect(shown.details?.channelId, 'alerts');
    expect(shown.details?.channelName, 'Alerts');
    expect(shown.details?.importance, Importance.high);
  });

  test('a request returns whether notifications are on after it', () async {
    expect(await GDNotificationService(FakeNotificationPlugin(isEnabledAfterRequest: true)).requestPermission(), isTrue);
    expect(await GDNotificationService(FakeNotificationPlugin()).requestPermission(), isFalse);
  });

  test('a failed set-up fails that call and is tried again on the next one', () async {
    final failure = StateError('plugin');
    final plugin = FakeNotificationPlugin(initializeFailure: failure, isEnabled: true);
    final service = GDNotificationService(plugin);

    await expectLater(service.areEnabled(), throwsA(failure));
    expect(await service.areEnabled(), isTrue);
    expect(plugin.calls.where((call) => call.startsWith('initialize')), hasLength(2));
    expect(plugin.channels, hasLength(1));
  });

  test('with no Android plugin it is unsupported: off, never granted, and posts nothing', () async {
    final service = GDNotificationService(null);

    expect(service.isSupported, isFalse);
    expect(await service.areEnabled(), isFalse);
    expect(await service.requestPermission(), isFalse);
    await service.show(channel: GDNotificationChannel.alerts, body: 'Body', title: 'Title', id: 1);
  });
}
