import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../di/di.dart';
import '../../../../shared/helpers/bloc/gd_event_transformers.dart';
import '../../../clock/domain/repositories/clock_repo.dart';
import '../../domain/entities/water_intake_entity.dart';
import '../../domain/entities/water_preferences_entity.dart';
import '../../domain/repositories/water_repo.dart';
import '../../domain/usecases/add_water_uc.dart';
import '../../domain/usecases/remove_water_uc.dart';
import '../../domain/usecases/update_water_preferences_uc.dart';
import '../../domain/usecases/watch_today_water_uc.dart';

part 'water_event.dart';
part 'water_state.dart';

// Today's water, with the goal and glass size. A change emits nothing itself: what is watched follows the database.
final class WaterBloc extends Bloc<WaterEvent, WaterState> {
  WaterBloc() : super(const WaterLoadingState()) {
    on<_WaterWatchEvent>(_watchEventHandler);
    on<WaterGlassAddEvent>(_addEventHandler, transformer: sequential());
    on<WaterGlassUndoEvent>(_undoEventHandler, transformer: sequential());
    on<WaterPreferencesChangeEvent>(_preferencesEventHandler, transformer: sequential());

    add(const _WaterWatchEvent());
  }

  final _addWater = AddWaterUseCase(getIt.get<WaterRepository>());
  final _removeWater = RemoveWaterUseCase(getIt.get<WaterRepository>());
  final _updatePreferences = UpdateWaterPreferencesUseCase(getIt.get<WaterRepository>());
  final _watchTodayWater = WatchTodayWaterUseCase(getIt.get<ClockRepository>(), getIt.get<WaterRepository>());

  static final _log = Logger('Water');

  // Only the first failure of a run is logged: a failed read is tried again every minute.
  bool _isFailing = false;

  Future<void> _watchEventHandler(_WaterWatchEvent event, Emitter<WaterState> emit) => emit.forEach(
    _watchTodayWater.execute(null),
    onData: (result) => result.fold(
      (failure) {
        if (!_isFailing) _log.severe('Water read failed', failure.error, failure.stackTrace);
        _isFailing = true;
        return const WaterLoadErrorState();
      },
      (intake) {
        _isFailing = false;
        return WaterLoadedState(intake: intake);
      },
    ),
  );

  Future<void> _addEventHandler(WaterGlassAddEvent event, Emitter<WaterState> emit) async =>
      (await _addWater.execute(event.ml)).fold((failure) => _emitSaveError('Logging a glass failed', failure, emit), (_) {});

  Future<void> _undoEventHandler(WaterGlassUndoEvent event, Emitter<WaterState> emit) async =>
      (await _removeWater.execute(event.logId)).fold((failure) => _emitSaveError('Undoing a glass failed', failure, emit), (_) {});

  Future<void> _preferencesEventHandler(WaterPreferencesChangeEvent event, Emitter<WaterState> emit) async => (await _updatePreferences.execute(
    (preferences) => switch (event) {
      WaterGoalChangeEvent(:final stepMl) => preferences.withGoalChangedBy(stepMl),
      WaterGlassSizeChangeEvent(:final glassSize) => preferences.withGlassSize(glassSize),
    },
  )).fold((failure) => _emitSaveError('Saving the water preferences failed', failure, emit), (_) {});

  // Going back to the state before lets the same failure reach the listener again.
  void _emitSaveError(String message, GDException failure, Emitter<WaterState> emit) {
    _log.severe(message, failure.error, failure.stackTrace);
    final previous = state;
    emit(WaterSaveErrorState(intake: previous.intake));
    emit(previous);
  }
}
