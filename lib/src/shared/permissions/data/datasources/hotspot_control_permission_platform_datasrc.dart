import '../../../../../base/gateway/platform/pigeon/hotspot_api.g.dart';
import '../../domain/entities/permission_status_enum.dart';
import 'permission_platform_datasrc.dart';

// The app's accessibility service, which taps the hotspot switch; only system Settings can switch it on, so it is never denied, only blocked.
final class HotspotControlPermissionPlatformDatasource implements PermissionPlatformDatasource {
  const HotspotControlPermissionPlatformDatasource(this._api);

  final HotspotApi _api;

  @override
  Future<PermissionStatus> check() async => await _api.hasControlAccess() ? PermissionStatus.granted : PermissionStatus.blocked;

  @override
  Future<PermissionStatus> request() => check();

  @override
  Future<void> openSettings() => _api.openControlAccessSettings();
}
