import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/hotspot_api.g.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/shared/permissions/data/datasources/hotspot_control_permission_platform_datasrc.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';

void main() {
  test('is granted while the service is on and otherwise blocked, since only Settings can switch it on', () async {
    final api = _FakeHotspotApi();
    final datasource = HotspotControlPermissionPlatformDatasource(api);
    expect(await datasource.check(), PermissionStatus.blocked);
    expect(await datasource.request(), PermissionStatus.blocked);

    api.hasAccess = true;
    expect(await datasource.check(), PermissionStatus.granted);
  });

  test('opens the accessibility settings', () async {
    final api = _FakeHotspotApi();
    await HotspotControlPermissionPlatformDatasource(api).openSettings();

    expect(api.openedSettingsCount, 1);
  });

  test('the guide names the service exactly as Android lists it', () {
    for (final (language, folder) in [('en', 'values'), ('vi', 'values-vi')]) {
      final label = lookupGDLocalizations(Locale(language)).permissionHotspotControlLabel;

      expect(File('android/app/src/main/res/$folder/strings.xml').readAsStringSync(), contains('<string name="hotspot_accessibility_label">$label</string>'));
    }
  });
}

// The service in memory; no platform channel.
final class _FakeHotspotApi extends HotspotApi {
  bool hasAccess = false;
  int openedSettingsCount = 0;

  @override
  Future<bool> hasControlAccess() async => hasAccess;

  @override
  Future<void> openControlAccessSettings() async => openedSettingsCount++;
}
