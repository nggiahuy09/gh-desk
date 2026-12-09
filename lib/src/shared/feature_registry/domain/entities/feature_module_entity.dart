import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../../l10n/gd_strings.dart';

// A feature the user can switch on and off in Settings; its flag is stored under `feature.<id>.enabled`.
@immutable
final class FeatureModuleEntity with Equatable {
  const FeatureModuleEntity({required List<String> dependsOn, required this.id, required this.enabledByDefault, required this.title}) : _dependsOn = dependsOn;

  // Ids of the modules that must be active for this one to run.
  final List<String> _dependsOn;
  final String id;
  // Used until the user switches the module for the first time.
  final bool enabledByDefault;
  // The module's name in Settings, in the app's language.
  final String Function(GDLocalizations strings) title;

  List<String> get dependsOn => List.unmodifiable(_dependsOn);

  // title is left out: two closures never compare equal, and the id already names the module.
  @override
  List<Object?> get props => [_dependsOn, id, enabledByDefault];
}
