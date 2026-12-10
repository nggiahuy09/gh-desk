import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/permission_kind_enum.dart';
import '../entities/permission_status_enum.dart';

// The permission gate every module asks through; a kind the platform cannot check is unavailable.
abstract class PermissionRepository {
  Future<Either<GDException, Map<PermissionKind, PermissionStatus>>> check(Set<PermissionKind> kinds);

  // Checked now, then again each time the app comes back to the foreground or a request finishes.
  Stream<Either<GDException, Map<PermissionKind, PermissionStatus>>> watch(Set<PermissionKind> kinds);

  // Shows the system pop-up when it still can; the result is the status after it closes.
  Future<Either<GDException, PermissionStatus>> request(PermissionKind kind);

  // Opens the system screen where the user grants it.
  Future<Either<GDException, void>> openSettings(PermissionKind kind);
}
