import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../base/extensions/bloc_extension.dart';
import '../../../../../di/di.dart';
import '../../../../shared/helpers/bloc/gd_event_transformers.dart';
import '../../domain/entities/installed_app_entity.dart';
import '../../domain/repositories/apps_repo.dart';
import '../../domain/usecases/get_app_icon_uc.dart';
import '../../domain/usecases/get_apps_uc.dart';
import '../../domain/usecases/open_app_uc.dart';

part 'apps_event.dart';
part 'apps_state.dart';

// The phone's apps, and the icon of each once the view asks for it.
final class AppsBloc extends Bloc<AppsEvent, AppsState> {
  AppsBloc() : super(AppsLoadingState()) {
    on<AppsRefreshEvent>(_refreshEventHandler, transformer: sequential());
    on<AppsIconLoadEvent>(_iconLoadEventHandler);
    on<AppsOpenEvent>(_openEventHandler);

    add(const AppsRefreshEvent());
  }

  final _getAppIcon = GetAppIconUseCase(getIt.get<AppsRepository>());
  final _getApps = GetAppsUseCase(getIt.get<AppsRepository>());
  final _openApp = OpenAppUseCase(getIt.get<AppsRepository>());

  static final _log = Logger('Apps');

  // Loaded or on their way; a failed one is taken out, so the view can ask again.
  final Set<InstalledAppEntity> _requestedIcons = {};

  // A failed read keeps the apps already showing.
  Future<void> _refreshEventHandler(AppsRefreshEvent event, Emitter<AppsState> emit) async {
    if (state.apps.isEmpty) emit(AppsLoadingState());

    final result = await _getApps.execute(null);
    result.fold(
      (failure) {
        _log.severe('Reading the apps failed', failure.error, failure.stackTrace);
        if (state.apps.isEmpty) emit(AppsLoadErrorState());
      },
      (apps) => emit(AppsLoadedState(apps: apps, icons: state.icons)),
    );
  }

  Future<void> _iconLoadEventHandler(AppsIconLoadEvent event, Emitter<AppsState> emit) async {
    if (!_requestedIcons.add(event.app)) return;

    final icon = (await _getAppIcon.execute(GetAppIconInput(event.app, event.sizePx))).toNullable();
    if (icon == null) {
      _requestedIcons.remove(event.app);
      return;
    }
    emit(AppsLoadedState(apps: state.apps, icons: {...state.icons, event.app: icon}));
  }

  Future<void> _openEventHandler(AppsOpenEvent event, Emitter<AppsState> emit) async {
    final failure = (await _openApp.execute(event.app)).getLeft().toNullable();
    if (failure == null) return;

    // Without the error itself: it names the app, which a shared log must not.
    _log.warning('Opening an app failed: ${failure.error.runtimeType}');
    emit(AppsOpenErrorState(apps: state.apps, icons: state.icons, appLabel: event.app.label));
    emit(AppsLoadedState(apps: state.apps, icons: state.icons));
    maybeAdd(const AppsRefreshEvent());
  }
}
