import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/notification/gd_notification_service.dart';

import '../../../helpers/fake_notification_plugin.dart';

void main() {
  test('sets the plugin up once, with the status bar icon and every channel, on first use', () async {
    final plugin = FakeNotificationPlugin(isEnabled: true);
    final service = GDNotificationService(plugin);

    expect(await service.areEnabled(), isTrue);
    expect(await service.areEnabled(), isTrue);
    await service.show(kind: GDNotificationKind.batteryHot, body: (_) => 'Body', title: (_) => 'Title');

    expect(plugin.calls, [
      'initialize:ic_notification',
      'createNotificationChannel:alerts',
      'areNotificationsEnabled',
      'areNotificationsEnabled',
      'show:1',
    ]);
  });

  test('the alerts channel is high importance and named in the phone language', () async {
    final plugin = FakeNotificationPlugin();

    await GDNotificationService(plugin, () => const [Locale('vi')]).areEnabled();

    final channel = plugin.channels.single;
    expect(channel.id, 'alerts');
    expect(channel.name, 'Cảnh báo');
    expect(channel.description, 'Cảnh báo từ GH Deck, như pin quá nóng hoặc đã sạc đầy.');
    expect(channel.importance, Importance.high);
  });

  test('a phone language the app lacks names the channel in English', () async {
    final plugin = FakeNotificationPlugin();

    await GDNotificationService(plugin, () => const [Locale('fr')]).areEnabled();

    expect(plugin.channels.single.name, 'Alerts');
  });

  test("shows a notification with its kind's id, on its kind's channel", () async {
    final plugin = FakeNotificationPlugin();

    await GDNotificationService(plugin).show(kind: GDNotificationKind.batteryFull, body: (_) => 'Battery at 100%', title: (_) => 'Battery full');

    final shown = plugin.shown.single;
    expect((shown.id, shown.title, shown.body), (2, 'Battery full', 'Battery at 100%'));
    expect(shown.details?.channelId, 'alerts');
    expect(shown.details?.channelName, 'Alerts');
    expect(shown.details?.importance, Importance.high);
  });

  test('a request returns whether notifications are on after it', () async {
    expect(await GDNotificationService(FakeNotificationPlugin(isEnabledAfterRequest: true)).requestPermission(), isTrue);
    expect(await GDNotificationService(FakeNotificationPlugin()).requestPermission(), isFalse);
  });

  // Android 13+ answers a request with the runtime permission alone, which stays granted when the app's notifications are off.
  test('a request granted by Android with notifications switched off for the app returns false', () async {
    final plugin = FakeNotificationPlugin(isPermissionGranted: true);

    expect(await GDNotificationService(plugin).requestPermission(), isFalse);
  });

  test('every notification kind has its own id', () {
    final ids = GDNotificationKind.values.map((kind) => kind.id).toList();

    expect(ids.toSet(), hasLength(ids.length));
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
    await service.show(kind: GDNotificationKind.batteryHot, body: (_) => 'Body', title: (_) => 'Title');
  });
}
