part of 'settings_modules_bloc.dart';

@immutable
sealed class SettingsModulesEvent {
  const SettingsModulesEvent();
}

final class _SettingsModulesWatchEvent extends SettingsModulesEvent {
  const _SettingsModulesWatchEvent();
}

final class SettingsModuleToggleEvent extends SettingsModulesEvent {
  const SettingsModuleToggleEvent(this.module, {required this.isEnabled});

  final FeatureModuleEntity module;
  final bool isEnabled;
}
