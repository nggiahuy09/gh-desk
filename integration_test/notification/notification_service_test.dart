import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/notification/gd_notification_service.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Without POST_NOTIFICATIONS granted Android drops the notification silently, so the channel is what this checks;
  // with it granted (adb shell pm grant com.gh.deck android.permission.POST_NOTIFICATIONS) the test notification shows.
  testWidgets(
    'posts a test notification on the alerts channel',
    (_) async {
      final service = GDNotificationService.create();
      expect(service.isSupported, isTrue);

      await service.show(kind: GDNotificationKind.batteryHot, body: (_) => 'Test notification from the GH Deck device tests.', title: (_) => 'GH Deck');

      final channels = await FlutterLocalNotificationsPlugin().resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.getNotificationChannels();
      final alerts = channels?.singleWhere((channel) => channel.id == GDNotificationChannel.alerts.id);
      expect(alerts?.importance, Importance.high);
    },
    skip: defaultTargetPlatform != TargetPlatform.android,
  );
}
