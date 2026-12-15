part of 'battery_settings_bloc.dart';

// Every state carries what the section shows: the defaults, and the module off, until the first read.
@immutable
sealed class BatterySettingsState with Equatable {
  const BatterySettingsState({required this.preferences, required this.isModuleActive});

  final BatteryAlertPreferencesEntity preferences;
  // Whether the Battery alerts module runs; while it does not, the section says how to turn it on.
  final bool isModuleActive;

  @override
  List<Object?> get props => [preferences, isModuleActive];
}

final class BatterySettingsLoadingState extends BatterySettingsState {
  const BatterySettingsLoadingState() : super(preferences: const BatteryAlertPreferencesEntity(), isModuleActive: false);
}

final class BatterySettingsLoadedState extends BatterySettingsState {
  const BatterySettingsLoadedState({required super.preferences, required super.isModuleActive});
}

final class BatterySettingsLoadErrorState extends BatterySettingsState {
  const BatterySettingsLoadErrorState({required super.preferences, required super.isModuleActive});
}

final class BatterySettingsSavingState extends BatterySettingsState {
  const BatterySettingsSavingState({required super.preferences, required super.isModuleActive});
}

// What was shown stays; the view shows a brief error.
final class BatterySettingsSaveErrorState extends BatterySettingsState {
  const BatterySettingsSaveErrorState({required super.preferences, required super.isModuleActive});
}
