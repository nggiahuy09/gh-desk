import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:logging/logging.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../di/di.dart';
import '../../../../shared/feature_registry/domain/entities/feature_module_entity.dart';
import '../../../../shared/feature_registry/domain/entities/feature_registry.dart';
import '../../../../shared/feature_registry/domain/entities/feature_status_entity.dart';
import '../../../../shared/feature_registry/domain/repositories/feature_registry_repo.dart';
import '../../../../shared/feature_registry/domain/usecases/set_feature_enabled_uc.dart';
import '../../../../shared/feature_registry/domain/usecases/watch_feature_statuses_uc.dart';
import '../../../../shared/permissions/domain/entities/permission_kind_enum.dart';
import '../../../../shared/permissions/domain/repositories/permission_repo.dart';
import '../../../../shared/permissions/domain/usecases/check_permissions_uc.dart';

part 'settings_modules_event.dart';
part 'settings_modules_state.dart';

final class SettingsModulesBloc extends Bloc<SettingsModulesEvent, SettingsModulesState> {
  SettingsModulesBloc() : super(const SettingsModulesLoadingState()) {
    on<_SettingsModulesWatchEvent>(_watchEventHandler);
    on<SettingsModuleToggleEvent>(_toggleEventHandler);

    add(const _SettingsModulesWatchEvent());
  }

  final _checkPermissions = CheckPermissionsUseCase(getIt.get<PermissionRepository>());
  final _setEnabled = SetFeatureEnabledUseCase(getIt.get<FeatureRegistryRepository>());
  final _watchStatuses = WatchFeatureStatusesUseCase(getIt.get<FeatureRegistry>(), getIt.get<FeatureRegistryRepository>(), getIt.get<PermissionRepository>());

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
  // Re-emitting the loaded list first lets a repeated failure or permission prompt reach the listener again.
  // With no statuses a read error is showing, so neither emit may replace it with an empty list.
  // Switching on is saved only once every permission the module needs is granted; otherwise the view opens the permission guide.
  Future<void> _toggleEventHandler(SettingsModuleToggleEvent event, Emitter<SettingsModulesState> emit) async {
    if (state.statuses.isNotEmpty) emit(SettingsModulesLoadedState(statuses: state.statuses));

    if (event.isEnabled && event.module.permissions.isNotEmpty) {
      final missing = await _missingPermissionOf(event.module);
      final shouldStop = missing.fold(
        (failure) {
          _log.severe('Checking permissions of module ${event.module.id} failed', failure.error, failure.stackTrace);
          if (state.statuses.isNotEmpty) emit(SettingsModuleToggleErrorState(statuses: state.statuses));
          return true;
        },
        (permission) {
          if (permission == null) return false;
          _log.info('Module ${event.module.id} needs ${permission.name}');
          if (state.statuses.isNotEmpty) emit(SettingsModulePermissionNeededState(statuses: state.statuses, module: event.module, permission: permission));
          return true;
        },
      );
      if (shouldStop) return;
    }

    final result = await _setEnabled.execute(SetFeatureEnabledInput(event.module, isEnabled: event.isEnabled));
    result.fold(
      (failure) {
        _log.severe('Switching module ${event.module.id} failed', failure.error, failure.stackTrace);
        if (state.statuses.isNotEmpty) emit(SettingsModuleToggleErrorState(statuses: state.statuses));
      },
      (_) => _log.info('Module ${event.module.id} switched ${event.isEnabled ? 'on' : 'off'}'),
    );
  }

  // Checked now rather than read from the statuses, which may not have caught up with a grant yet.
  Future<Either<GDException, PermissionKind?>> _missingPermissionOf(FeatureModuleEntity module) async {
    final result = await _checkPermissions.execute(module.permissions.toSet());
    return result.map((statuses) => module.permissions.where((kind) => !(statuses[kind]?.isGranted ?? false)).firstOrNull);
  }
}
