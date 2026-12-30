import '../../../../../l10n/gd_strings.dart';

// A permission a module can need; each one names itself and explains why in the app's language.
enum PermissionKind {
  notificationAccess(isRestrictedSetting: true, body: _notificationAccessBody, label: _notificationAccessLabel, title: _notificationAccessTitle),
  location(isRestrictedSetting: false, body: _locationBody, label: _locationLabel, title: _locationTitle),
  bluetooth(isRestrictedSetting: false, body: _bluetoothBody, label: _bluetoothLabel, title: _bluetoothTitle),
  postNotifications(isRestrictedSetting: false, body: _postNotificationsBody, label: _postNotificationsLabel, title: _postNotificationsTitle),
  hotspotControl(isRestrictedSetting: true, body: _hotspotControlBody, label: _hotspotControlLabel, title: _hotspotControlTitle);

  const PermissionKind({required this.isRestrictedSetting, required this.body, required this.label, required this.title});

  // Android 13+ blocks it for apps installed outside Play until the user allows restricted settings in App info.
  final bool isRestrictedSetting;
  final String Function(GDLocalizations strings) body;
  final String Function(GDLocalizations strings) label;
  final String Function(GDLocalizations strings) title;
}

String _notificationAccessBody(GDLocalizations strings) => strings.permissionNotificationAccessBody;

String _notificationAccessLabel(GDLocalizations strings) => strings.permissionNotificationAccessLabel;

String _notificationAccessTitle(GDLocalizations strings) => strings.permissionNotificationAccessTitle;

String _locationBody(GDLocalizations strings) => strings.permissionLocationBody;

String _locationLabel(GDLocalizations strings) => strings.permissionLocationLabel;

String _locationTitle(GDLocalizations strings) => strings.permissionLocationTitle;

String _bluetoothBody(GDLocalizations strings) => strings.permissionBluetoothBody;

String _bluetoothLabel(GDLocalizations strings) => strings.permissionBluetoothLabel;

String _bluetoothTitle(GDLocalizations strings) => strings.permissionBluetoothTitle;

String _postNotificationsBody(GDLocalizations strings) => strings.permissionPostNotificationsBody;

String _postNotificationsLabel(GDLocalizations strings) => strings.permissionPostNotificationsLabel;

String _postNotificationsTitle(GDLocalizations strings) => strings.permissionPostNotificationsTitle;

String _hotspotControlBody(GDLocalizations strings) => strings.permissionHotspotControlBody;

String _hotspotControlLabel(GDLocalizations strings) => strings.permissionHotspotControlLabel;

String _hotspotControlTitle(GDLocalizations strings) => strings.permissionHotspotControlTitle;
