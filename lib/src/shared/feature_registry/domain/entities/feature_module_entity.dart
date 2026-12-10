import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../../l10n/gd_strings.dart';
import '../../../permissions/domain/entities/permission_kind_enum.dart';

// A feature the user can switch on and off in Settings; its flag is stored under `feature.<id>.enabled`.
@immutable
final class FeatureModuleEntity with Equatable {
  const FeatureModuleEntity({required List<String> dependsOn, required this.id, required this.enabledByDefault, required this.title, List<PermissionKind> permissions = const []})
    : _dependsOn = dependsOn,
      _permissions = permissions;

  // Ids of the modules that must be active for this one to run.
  final List<String> _dependsOn;
  // Permissions that must be granted for it to run; it is switched on only once they are.
  final List<PermissionKind> _permissions;
  final String id;
  // Used until the user switches the module for the first time.
  final bool enabledByDefault;
  // The module's name in Settings, in the app's language.
  final String Function(GDLocalizations strings) title;

  List<String> get dependsOn => List.unmodifiable(_dependsOn);

  List<PermissionKind> get permissions => List.unmodifiable(_permissions);

  // title is left out: two closures never compare equal, and the id already names the module.
  @override
  List<Object?> get props => [_dependsOn, _permissions, id, enabledByDefault];
}
