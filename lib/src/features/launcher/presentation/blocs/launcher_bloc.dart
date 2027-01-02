import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../di/di.dart';
import '../../domain/repositories/launcher_repo.dart';
import '../../domain/usecases/check_default_launcher_uc.dart';
import '../../domain/usecases/open_launcher_settings_uc.dart';

part 'launcher_event.dart';
part 'launcher_state.dart';

// Whether GH Deck is the phone's launcher, checked when the view asks, and the way to Android's page for it.
final class LauncherBloc extends Bloc<LauncherEvent, LauncherState> {
  LauncherBloc() : super(const LauncherLoadingState()) {
    on<LauncherCheckEvent>(_checkEventHandler);
    on<LauncherSettingsOpenEvent>(_settingsOpenEventHandler);
  }

  final _checkDefault = CheckDefaultLauncherUseCase(getIt.get<LauncherRepository>());
  final _openSettings = OpenLauncherSettingsUseCase(getIt.get<LauncherRepository>());

  static final _log = Logger('Launcher');

  Future<void> _checkEventHandler(LauncherCheckEvent event, Emitter<LauncherState> emit) async {
    final result = await _checkDefault.execute(null);
    final failure = result.getLeft().toNullable();
    if (failure != null) _log.severe('Checking the launcher failed', failure.error, failure.stackTrace);
    emit(LauncherCheckedState(isDefault: result.toNullable()));
  }

  Future<void> _settingsOpenEventHandler(LauncherSettingsOpenEvent event, Emitter<LauncherState> emit) async {
    final failure = (await _openSettings.execute(null)).getLeft().toNullable();
    if (failure == null) return;

    _log.severe('Opening the launcher settings failed', failure.error, failure.stackTrace);
    emit(LauncherSettingsErrorState(isDefault: state.isDefault));
    emit(LauncherCheckedState(isDefault: state.isDefault));
  }
}
