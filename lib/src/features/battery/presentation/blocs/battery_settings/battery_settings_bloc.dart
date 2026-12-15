import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../../base/extensions/stream_extension.dart';
import '../../../../../../di/di.dart';
import '../../../../../shared/feature_registry/domain/entities/feature_registry.dart';
import '../../../../../shared/feature_registry/domain/repositories/feature_registry_repo.dart';
import '../../../../../shared/feature_registry/domain/usecases/watch_feature_statuses_uc.dart';
import '../../../../../shared/helpers/bloc/gd_event_transformers.dart';
import '../../../../../shared/permissions/domain/repositories/permission_repo.dart';
import '../../../domain/entities/battery_alert_preferences_entity.dart';
import '../../../domain/entities/battery_alerts_module.dart';
import '../../../domain/entities/battery_charge_limit_enum.dart';
import '../../../domain/entities/battery_hot_threshold_enum.dart';
import '../../../domain/repositories/battery_alert_repo.dart';
import '../../../domain/usecases/save_battery_alert_preferences_uc.dart';
import '../../../domain/usecases/watch_battery_alert_preferences_uc.dart';

part 'battery_settings_event.dart';
part 'battery_settings_state.dart';

// Settings › Battery: which alerts are on and their thresholds, saved at once, and whether the Battery alerts module runs.
final class BatterySettingsBloc extends Bloc<BatterySettingsEvent, BatterySettingsState> {
  BatterySettingsBloc() : super(const BatterySettingsLoadingState()) {
    on<_BatterySettingsWatchEvent>(_watchEventHandler);
    on<BatterySettingsChangeEvent>(_changeEventHandler, transformer: sequential());

    add(const _BatterySettingsWatchEvent());
  }

  final _savePreferences = SaveBatteryAlertPreferencesUseCase(getIt.get<BatteryAlertRepository>());
  final _watchPreferences = WatchBatteryAlertPreferencesUseCase(getIt.get<BatteryAlertRepository>());
  final _watchStatuses = WatchFeatureStatusesUseCase(getIt.get<FeatureRegistry>(), getIt.get<FeatureRegistryRepository>(), getIt.get<PermissionRepository>());

  static final _log = Logger('Battery');

  // A failed read of the preferences keeps what is shown (the defaults before the first good read).
  Future<void> _watchEventHandler(_BatterySettingsWatchEvent event, Emitter<BatterySettingsState> emit) => emit.forEach(
    _watchPreferences.execute(null).combineLatestWith(_watchStatuses.execute(null), (preferences, statuses) => (preferences, statuses)),
    onData: (values) {
      final (preferences, statuses) = values;
      final failure = preferences.getLeft().toNullable();
      if (failure != null) {
        _log.severe('Battery settings failed to load', failure.error, failure.stackTrace);
        return BatterySettingsLoadErrorState(preferences: state.preferences, isModuleActive: state.isModuleActive);
      }
      // The module statuses only feed the hint, so a failed read keeps the last one instead of hiding the settings.
      final isModuleActive = statuses.fold(
        (failure) {
          _log.warning('Module statuses failed to load; keeping the Battery alerts hint as it is', failure.error, failure.stackTrace);
          return state.isModuleActive;
        },
        (statuses) => statuses.any((status) => status.module.id == batteryAlertsModule.id && status.isActive),
      );
      return BatterySettingsLoadedState(preferences: preferences.getOrElse((_) => const BatteryAlertPreferencesEntity()), isModuleActive: isModuleActive);
    },
  );

  // The saving state already shows the new choice, so a tap on another control during the save sends it along; changes are
  // saved one after another. A failure goes back to what was shown before, and the saving state in between lets a repeated
  // failure reach the listener again.
  Future<void> _changeEventHandler(BatterySettingsChangeEvent event, Emitter<BatterySettingsState> emit) async {
    final previous = state.preferences;
    final preferences = BatteryAlertPreferencesEntity(
      chargeLimit: event.chargeLimit,
      hotThreshold: event.hotThreshold,
      isChargedAlertOn: event.isChargedAlertOn,
      isHotAlertOn: event.isHotAlertOn,
    );
    emit(BatterySettingsSavingState(preferences: preferences, isModuleActive: state.isModuleActive));

    final result = await _savePreferences.execute(preferences);
    result.fold(
      (failure) {
        _log.severe('Saving battery settings failed', failure.error, failure.stackTrace);
        emit(BatterySettingsSaveErrorState(preferences: previous, isModuleActive: state.isModuleActive));
      },
      (_) {
        _log.info(
          'Battery alerts: hot ${event.isHotAlertOn ? 'on' : 'off'} from ${event.hotThreshold.celsius} °C, '
          'charged ${event.isChargedAlertOn ? 'on' : 'off'} at ${event.chargeLimit.percent}%',
        );
        emit(BatterySettingsLoadedState(preferences: preferences, isModuleActive: state.isModuleActive));
      },
    );
  }
}
