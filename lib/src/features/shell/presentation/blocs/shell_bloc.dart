import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../di/di.dart';
import '../../../../shared/feature_registry/domain/entities/feature_registry.dart';
import '../../../../shared/feature_registry/domain/entities/feature_status_entity.dart';
import '../../../../shared/feature_registry/domain/repositories/feature_registry_repo.dart';
import '../../../../shared/feature_registry/domain/usecases/watch_feature_statuses_uc.dart';
import '../../../../shared/permissions/domain/repositories/permission_repo.dart';

part 'shell_event.dart';
part 'shell_state.dart';

final class ShellBloc extends Bloc<ShellEvent, ShellState> {
  ShellBloc({required Set<String> pageModuleIds}) : _pageModuleIds = Set.unmodifiable(pageModuleIds), super(const ShellInitState()) {
    on<_ShellWatchEvent>(_watchEventHandler);

    add(const _ShellWatchEvent());
  }

  // Modules that have a page; the others never get one, whether active or not.
  final Set<String> _pageModuleIds;
  final _watchStatuses = WatchFeatureStatusesUseCase(getIt.get<FeatureRegistry>(), getIt.get<FeatureRegistryRepository>(), getIt.get<PermissionRepository>());

  static final _log = Logger('Shell');

  // A failed read keeps the pages already showing, so a passing error never empties the lock screen; Home always stays.
  // Equal lists are not emitted again, so switching a module without a page does not rebuild the pager.
  Future<void> _watchEventHandler(_ShellWatchEvent event, Emitter<ShellState> emit) => emit.forEach(
    _watchStatuses.execute(null),
    onData: (result) => result.fold(
      (failure) {
        _log.severe('Module statuses failed to load; keeping the current pages', failure.error, failure.stackTrace);
        return state;
      },
      (statuses) => ShellPagesChangedState(moduleIds: _pageIdsOf(statuses)),
    ),
  );

  List<String> _pageIdsOf(List<FeatureStatusEntity> statuses) =>
      statuses.where((status) => status.isActive && _pageModuleIds.contains(status.module.id)).map((status) => status.module.id).toList();
}
