import '../../../../../base/gateway/notification/gd_notification_service.dart';
import '../../../../../base/gateway/platform/pigeon/app_settings_api.g.dart';
import '../../domain/entities/permission_status_enum.dart';
import 'permission_platform_datasrc.dart';

// Permission to post notifications (POST_NOTIFICATIONS on Android 13+), read through the notification service.
final class NotificationPermissionPlatformDatasource implements PermissionPlatformDatasource {
  NotificationPermissionPlatformDatasource(this._appSettings, this._notifications);

  final AppSettingsApi _appSettings;
  final GDNotificationService _notifications;

  // A request refused since notifications were last on: the permission gate checks again right after every request,
  // and without this that check would read denied and hide the Settings way out again.
  bool _wasRefused = false;

  // Android cannot say whether its pop-up would still show, so notifications that are off read as denied until a request is
  // refused, then blocked until they are on again (this resets when the app restarts).
  @override
  Future<PermissionStatus> check() async {
    if (!_notifications.isSupported) return PermissionStatus.unavailable;
    if (await _notifications.areEnabled()) {
      _wasRefused = false;
      return PermissionStatus.granted;
    }
    return _wasRefused ? PermissionStatus.blocked : PermissionStatus.denied;
  }

  // Android shows its pop-up twice at most and before Android 13 not at all, then refuses at once; a refusal counts as
  // blocked, so the guide offers Settings, which always works.
  @override
  Future<PermissionStatus> request() async {
    if (!_notifications.isSupported) return PermissionStatus.unavailable;
    _wasRefused = !await _notifications.requestPermission();
    return _wasRefused ? PermissionStatus.blocked : PermissionStatus.granted;
  }

  @override
  Future<void> openSettings() => _appSettings.openNotificationSettings();
}
