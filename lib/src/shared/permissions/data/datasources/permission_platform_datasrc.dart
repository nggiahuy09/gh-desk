import '../../domain/entities/permission_kind_enum.dart';
import '../../domain/entities/permission_status_enum.dart';

// The platform side of one permission kind.
abstract interface class PermissionPlatformDatasource {
  Future<PermissionStatus> check();

  // Shows the system pop-up when the status is denied; returns the status after it closes.
  Future<PermissionStatus> request();

  Future<void> openSettings();
}

// One datasource per kind the platform supports; a kind with none is unavailable.
final class PermissionPlatformDatasources {
  const PermissionPlatformDatasources(this._byKind);

  final Map<PermissionKind, PermissionPlatformDatasource> _byKind;

  PermissionPlatformDatasource? of(PermissionKind kind) => _byKind[kind];
}
