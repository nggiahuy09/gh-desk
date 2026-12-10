import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../permissions/domain/entities/permission_kind_enum.dart';
import 'feature_module_entity.dart';

@immutable
final class FeatureStatusEntity with Equatable {
  const FeatureStatusEntity({required this.module, required this.isEnabled, this.blockedBy, this.missingPermission});

  // The first module this one depends on that is not active; null when nothing blocks it.
  final FeatureModuleEntity? blockedBy;
  final FeatureModuleEntity module;
  // The first permission it needs that is not granted, whether or not it is switched on.
  final PermissionKind? missingPermission;
  // The user's switch, or the module's default until it is first switched.
  final bool isEnabled;

  // Only an active module may show a page or run a service.
  bool get isActive => isEnabled && blockedBy == null && missingPermission == null;

  @override
  List<Object?> get props => [blockedBy, module, missingPermission, isEnabled];
}
