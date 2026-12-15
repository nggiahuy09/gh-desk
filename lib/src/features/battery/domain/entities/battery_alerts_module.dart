import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/feature_registry/domain/entities/feature_module_entity.dart';
import '../../../../shared/permissions/domain/entities/permission_kind_enum.dart';

// Battery alerts post notifications, so the module runs only once they are allowed; off until the user switches it on,
// so the app never asks for the permission unprompted.
const batteryAlertsModule = FeatureModuleEntity(
  dependsOn: [],
  id: 'batteryAlerts',
  enabledByDefault: false,
  title: _title,
  permissions: [PermissionKind.postNotifications],
);

String _title(GDLocalizations strings) => strings.batteryAlertsModuleTitle;
