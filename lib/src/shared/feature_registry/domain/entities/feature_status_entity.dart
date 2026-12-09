import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'feature_module_entity.dart';

@immutable
final class FeatureStatusEntity with Equatable {
  const FeatureStatusEntity(this.module, {required this.isActive, required this.isEnabled});

  final FeatureModuleEntity module;
  // Enabled and every module it depends on is active: only then may it show a page or run a service.
  final bool isActive;
  // The user's switch, or the module's default until it is first switched.
  final bool isEnabled;

  @override
  List<Object?> get props => [module, isActive, isEnabled];
}
