part of 'settings_modules_bloc.dart';

// Every state carries the statuses; they are empty until the first read succeeds.
@immutable
sealed class SettingsModulesState with Equatable {
  const SettingsModulesState({required List<FeatureStatusEntity> statuses}) : _statuses = statuses;

  final List<FeatureStatusEntity> _statuses;

  List<FeatureStatusEntity> get statuses => List.unmodifiable(_statuses);

  @override
  List<Object?> get props => [_statuses];
}

final class SettingsModulesLoadingState extends SettingsModulesState {
  const SettingsModulesLoadingState() : super(statuses: const []);
}

final class SettingsModulesLoadErrorState extends SettingsModulesState {
  const SettingsModulesLoadErrorState() : super(statuses: const []);
}

final class SettingsModulesLoadedState extends SettingsModulesState {
  const SettingsModulesLoadedState({required super.statuses});
}

// The list stays as it was; the view shows a brief error.
final class SettingsModuleToggleErrorState extends SettingsModulesState {
  const SettingsModuleToggleErrorState({required super.statuses});
}

// Navigation: the view opens the guide for the permission and, once it is granted, switches the module on again.
final class SettingsModulePermissionNeededState extends SettingsModulesState {
  const SettingsModulePermissionNeededState({required super.statuses, required this.module, required this.permission});

  final FeatureModuleEntity module;
  final PermissionKind permission;

  @override
  List<Object?> get props => [...super.props, module, permission];
}
