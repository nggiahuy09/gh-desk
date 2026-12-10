import 'package:flutter/widgets.dart';

import '../domain/entities/feature_registry.dart';

// The lock-screen page of each module that has one; the shell shows it after Home while the module is active.
@immutable
final class FeaturePages {
  // Throws ArgumentError for a page whose module is not in the registry.
  FeaturePages(FeatureRegistry registry, Map<String, Widget Function(BuildContext context)> builders) : _builders = Map.unmodifiable(builders) {
    final unknownIds = _builders.keys.where((id) => !registry.ids.contains(id));
    if (unknownIds.isNotEmpty) throw ArgumentError.value(unknownIds.join(', '), 'builders', 'has pages for modules not in the registry');
  }

  final Map<String, Widget Function(BuildContext context)> _builders;

  Set<String> get moduleIds => Set.unmodifiable(_builders.keys);

  Widget Function(BuildContext context)? builderOf(String moduleId) => _builders[moduleId];
}
