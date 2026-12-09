import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

// A feature the user can switch on and off in Settings; its flag is stored under `feature.<id>.enabled`.
@immutable
final class FeatureModuleEntity with Equatable {
  const FeatureModuleEntity(List<String> dependsOn, this.id, {required this.enabledByDefault}) : _dependsOn = dependsOn;

  // Ids of the modules that must be active for this one to run.
  final List<String> _dependsOn;
  final String id;
  // Used until the user switches the module for the first time.
  final bool enabledByDefault;

  List<String> get dependsOn => List.unmodifiable(_dependsOn);

  @override
  List<Object?> get props => [_dependsOn, id, enabledByDefault];
}
