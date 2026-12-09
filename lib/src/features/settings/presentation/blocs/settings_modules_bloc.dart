import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../di/di.dart';
import '../../../../shared/feature_registry/domain/entities/feature_module_entity.dart';
import '../../../../shared/feature_registry/domain/entities/feature_registry.dart';
import '../../../../shared/feature_registry/domain/entities/feature_status_entity.dart';
import '../../../../shared/feature_registry/domain/repositories/feature_registry_repo.dart';
import '../../../../shared/feature_registry/domain/usecases/set_feature_enabled_uc.dart';
import '../../../../shared/feature_registry/domain/usecases/watch_feature_statuses_uc.dart';

part 'settings_modules_event.dart';
part 'settings_modules_state.dart';

final class SettingsModulesBloc extends Bloc<SettingsModulesEvent, SettingsModulesState> {
  SettingsModulesBloc() : super(const SettingsModulesLoadingState()) {
    on<_SettingsModulesWatchEvent>(_watchEventHandler);
    on<SettingsModuleToggleEvent>(_toggleEventHandler);

    add(const _SettingsModulesWatchEvent());
  }

  final _setEnabled = SetFeatureEnabledUseCase(getIt.get<FeatureRegistryRepository>());
  final _watchStatuses = WatchFeatureStatusesUseCase(getIt.get<FeatureRegistry>(), getIt.get<FeatureRegistryRepository>());

  static final _log = Logger('SettingsModules');

  // A failed read replaces the list with an error; the next good emission brings it back.
  Future<void> _watchEventHandler(_SettingsModulesWatchEvent event, Emitter<SettingsModulesState> emit) => emit.forEach(
    _watchStatuses.execute(null),
    onData: (result) => result.fold(
      (failure) {
        _log.severe('Module statuses failed to load', failure.error, failure.stackTrace);
        return const SettingsModulesLoadErrorState();
      },
      (statuses) => SettingsModulesLoadedState(statuses: statuses),
    ),
  );

  // The switch follows the watched statuses, so a successful write needs no emit here.
  // Re-emitting the loaded list first lets a repeated failure reach the listener again.
  // With no statuses a read error is showing, so neither emit may replace it with an empty list.
  Future<void> _toggleEventHandler(SettingsModuleToggleEvent event, Emitter<SettingsModulesState> emit) async {
    if (state.statuses.isNotEmpty) emit(SettingsModulesLoadedState(statuses: state.statuses));

    final result = await _setEnabled.execute(SetFeatureEnabledInput(event.module, isEnabled: event.isEnabled));
    result.fold(
      (failure) {
        _log.severe('Switching module ${event.module.id} failed', failure.error, failure.stackTrace);
        if (state.statuses.isNotEmpty) emit(SettingsModuleToggleErrorState(statuses: state.statuses));
      },
      (_) => _log.info('Module ${event.module.id} switched ${event.isEnabled ? 'on' : 'off'}'),
    );
  }
}
