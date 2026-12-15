import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/notification/gd_notification_service.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/app_settings_api.g.dart';
import 'package:gh_deck/src/shared/permissions/data/datasources/notification_permission_platform_datasrc.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';

import '../../../../../helpers/fake_notification_plugin.dart';

// Counts the calls instead of opening Android Settings.
final class _FakeAppSettingsApi extends AppSettingsApi {
  int _opened = 0;

  int get opened => _opened;

  @override
  Future<void> openNotificationSettings() async => _opened++;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('notifications on read as granted, off as denied', () async {
    expect(await _datasourceOf(FakeNotificationPlugin(isEnabled: true)).check(), PermissionStatus.granted);
    expect(await _datasourceOf(FakeNotificationPlugin()).check(), PermissionStatus.denied);
  });

  test('a granted request is granted; a refused one is blocked, so the guide offers Settings', () async {
    expect(await _datasourceOf(FakeNotificationPlugin(isEnabledAfterRequest: true)).request(), PermissionStatus.granted);
    expect(await _datasourceOf(FakeNotificationPlugin()).request(), PermissionStatus.blocked);
  });

  // The permission gate checks again right after every request; that check must not turn blocked back into denied.
  test('after a refused request, off reads as blocked until notifications are on again', () async {
    final plugin = FakeNotificationPlugin();
    final datasource = _datasourceOf(plugin);

    expect(await datasource.request(), PermissionStatus.blocked);
    expect(await datasource.check(), PermissionStatus.blocked);

    plugin.isEnabled = true;
    expect(await datasource.check(), PermissionStatus.granted);

    plugin.isEnabled = false;
    expect(await datasource.check(), PermissionStatus.denied);
  });

  test('opening settings opens the app notification settings', () async {
    final appSettings = _FakeAppSettingsApi();

    await _datasourceOf(FakeNotificationPlugin(), appSettings).openSettings();

    expect(appSettings.opened, 1);
  });

  test('a platform with no Android plugin is unavailable', () async {
    final datasource = _datasourceOf(null);

    expect(await datasource.check(), PermissionStatus.unavailable);
    expect(await datasource.request(), PermissionStatus.unavailable);
  });
}

NotificationPermissionPlatformDatasource _datasourceOf(FakeNotificationPlugin? plugin, [_FakeAppSettingsApi? appSettings]) =>
    NotificationPermissionPlatformDatasource(appSettings ?? _FakeAppSettingsApi(), GDNotificationService(plugin));
