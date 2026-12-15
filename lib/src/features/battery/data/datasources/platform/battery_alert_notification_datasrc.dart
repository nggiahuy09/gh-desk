import '../../../../../../base/gateway/notification/gd_notification_service.dart';
import '../../../../../../l10n/gd_strings.dart';

// Posts battery alerts through the notification service; on a platform without notifications it posts nothing.
final class BatteryAlertNotificationDatasource {
  const BatteryAlertNotificationDatasource(this._notifications);

  final GDNotificationService _notifications;

  Future<void> show({required GDNotificationKind kind, required String Function(GDLocalizations strings) body, required String Function(GDLocalizations strings) title}) =>
      _notifications.show(kind: kind, body: body, title: title);
}
