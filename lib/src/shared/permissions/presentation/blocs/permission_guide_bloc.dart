import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:logging/logging.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../di/di.dart';
import '../../domain/entities/permission_kind_enum.dart';
import '../../domain/entities/permission_status_enum.dart';
import '../../domain/repositories/permission_repo.dart';
import '../../domain/usecases/check_permissions_uc.dart';
import '../../domain/usecases/open_permission_settings_uc.dart';
import '../../domain/usecases/request_permission_uc.dart';
import '../../domain/usecases/watch_permission_status_uc.dart';

part 'permission_guide_event.dart';
part 'permission_guide_state.dart';

final class PermissionGuideBloc extends Bloc<PermissionGuideEvent, PermissionGuideState> {
  PermissionGuideBloc({required PermissionKind permission}) : _permission = permission, super(const PermissionGuideLoadingState()) {
    on<_PermissionGuideWatchEvent>(_watchEventHandler);
    on<PermissionGuideCheckAgainEvent>(_checkAgainEventHandler);
    on<PermissionGuideOpenSettingsEvent>(_openSettingsEventHandler);
    on<PermissionGuideRequestEvent>(_requestEventHandler);

    add(const _PermissionGuideWatchEvent());
  }

  final PermissionKind _permission;
  final _checkPermissions = CheckPermissionsUseCase(getIt.get<PermissionRepository>());
  final _openSettings = OpenPermissionSettingsUseCase(getIt.get<PermissionRepository>());
  final _requestPermission = RequestPermissionUseCase(getIt.get<PermissionRepository>());
  final _watchStatus = WatchPermissionStatusUseCase(getIt.get<PermissionRepository>());

  static final _log = Logger('PermissionGuide');

  // The status is checked again on every resume, so a grant made in system Settings closes the guide by itself.
  Future<void> _watchEventHandler(_PermissionGuideWatchEvent event, Emitter<PermissionGuideState> emit) => emit.forEach(_watchStatus.execute(_permission), onData: _stateOf);

  Future<void> _checkAgainEventHandler(PermissionGuideCheckAgainEvent event, Emitter<PermissionGuideState> emit) async {
    final result = await _checkPermissions.execute({_permission});
    emit(_stateOf(result.map((statuses) => statuses[_permission] ?? PermissionStatus.unavailable)));
  }

  // The loaded state in between lets a repeated failure reach the listener again.
  Future<void> _openSettingsEventHandler(PermissionGuideOpenSettingsEvent event, Emitter<PermissionGuideState> emit) async {
    final status = state.status;
    if (status != null) emit(PermissionGuideLoadedState(status: status));

    final result = await _openSettings.execute(_permission);
    result.fold((failure) {
      _log.severe('Opening settings for ${_permission.name} failed', failure.error, failure.stackTrace);
      emit(PermissionGuideActionErrorState(status: state.status));
    }, (_) => _log.info('Opened settings for ${_permission.name}'));
  }

  // The loaded state in between lets a repeated failure reach the listener again.
  Future<void> _requestEventHandler(PermissionGuideRequestEvent event, Emitter<PermissionGuideState> emit) async {
    final status = state.status;
    if (status != null) emit(PermissionGuideLoadedState(status: status));

    final result = await _requestPermission.execute(_permission);
    result.fold((failure) {
      _log.severe('Requesting ${_permission.name} failed', failure.error, failure.stackTrace);
      emit(PermissionGuideActionErrorState(status: state.status));
    }, (status) => emit(_stateOf(Right(status))));
  }

  PermissionGuideState _stateOf(Either<GDException, PermissionStatus> result) => result.fold(
    (failure) {
      _log.severe('Checking ${_permission.name} failed', failure.error, failure.stackTrace);
      return const PermissionGuideLoadErrorState();
    },
    (status) {
      if (!status.isGranted) return PermissionGuideLoadedState(status: status);
      _log.info('${_permission.name} granted');
      return const PermissionGuideGrantedState();
    },
  );
}
