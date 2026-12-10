import 'package:flutter/foundation.dart';

import '../../../permissions/domain/entities/permission_kind_enum.dart';
import '../../../permissions/domain/entities/permission_status_enum.dart';
import 'feature_module_entity.dart';
import 'feature_status_entity.dart';

// Every switchable module, in the order Settings and the page shell list them.
@immutable
final class FeatureRegistry {
  // Throws ArgumentError for an id that is not lowerCamelCase or is declared twice, and for a dependency not declared earlier in the list.
  FeatureRegistry(List<FeatureModuleEntity> modules) : _modules = List.unmodifiable(modules) {
    _validate();
  }

  final List<FeatureModuleEntity> _modules;

  // One segment of the settings key `feature.<id>.enabled`, and the same style as cache keys.
  static final _idPattern = RegExp(r'^[a-z][a-zA-Z0-9]*$');

  List<String> get ids => List.unmodifiable(_modules.map((module) => module.id));

  List<FeatureModuleEntity> get modules => _modules;

  // Every permission some module needs.
  Set<PermissionKind> get permissions => Set.unmodifiable(_modules.expand((module) => module.permissions));

  // A flag missing from enabledFlags falls back to the module's default; a permission missing from permissionStatuses counts as not granted.
  // Dependencies are declared earlier, so one pass in order settles each chain.
  List<FeatureStatusEntity> resolve(Map<String, bool> enabledFlags, [Map<PermissionKind, PermissionStatus> permissionStatuses = const {}]) {
    final activeIds = <String>{};
    final modulesById = {for (final module in _modules) module.id: module};
    final statuses = <FeatureStatusEntity>[];
    for (final module in _modules) {
      final blockedById = module.dependsOn.where((id) => !activeIds.contains(id)).firstOrNull;
      final missingPermission = module.permissions.where((kind) => !(permissionStatuses[kind]?.isGranted ?? false)).firstOrNull;
      final status = FeatureStatusEntity(
        module: module,
        isEnabled: enabledFlags[module.id] ?? module.enabledByDefault,
        blockedBy: modulesById[blockedById],
        missingPermission: missingPermission,
      );
      if (status.isActive) activeIds.add(module.id);
      statuses.add(status);
    }
    return List.unmodifiable(statuses);
  }

  // Requiring dependencies to come first also rules out self-dependencies and cycles.
  void _validate() {
    final declaredIds = <String>{};
    for (final module in _modules) {
      if (!_idPattern.hasMatch(module.id)) throw ArgumentError.value(module.id, 'id', 'must be lowerCamelCase');
      if (declaredIds.contains(module.id)) throw ArgumentError.value(module.id, 'id', 'is declared twice');
      for (final dependency in module.dependsOn) {
        if (!declaredIds.contains(dependency)) throw ArgumentError.value(dependency, 'dependsOn', '${module.id} may only depend on modules declared before it');
      }
      declaredIds.add(module.id);
    }
  }
}
