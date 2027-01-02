import '../../../../../base/gateway/platform/pigeon/kiosk_api.g.dart';

final class LauncherPlatformDatasource {
  const LauncherPlatformDatasource(this._api);

  final KioskApi _api;

  Future<bool> isDefault() => _api.isDefaultLauncher();

  Future<void> openSettings() => _api.openLauncherSettings();
}
