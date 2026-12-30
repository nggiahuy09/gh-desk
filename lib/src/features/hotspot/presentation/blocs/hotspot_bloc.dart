import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../di/di.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../domain/repositories/hotspot_repo.dart';
import '../../domain/usecases/set_hotspot_enabled_uc.dart';
import '../../domain/usecases/watch_hotspot_enabled_uc.dart';

part 'hotspot_event.dart';
part 'hotspot_state.dart';

// Whether the hotspot is on, as Android reports it, and switching it.
final class HotspotBloc extends Bloc<HotspotEvent, HotspotState> {
  HotspotBloc() : super(const HotspotLoadingState()) {
    on<_HotspotWatchEvent>(_watchEventHandler);
    on<HotspotSwitchEvent>(_switchEventHandler);

    add(const _HotspotWatchEvent());
  }

  final _setEnabled = SetHotspotEnabledUseCase(getIt.get<HotspotRepository>());
  final _watchEnabled = WatchHotspotEnabledUseCase(getIt.get<HotspotRepository>());

  static final _log = Logger('Hotspot');

  // One slow read says nothing about the hotspot, so the last state stays until this many reads in a row have failed.
  static const _maxFailedReads = 3;

  // Only the first failure of a run is logged: a failed read is tried again every few seconds.
  int _failedReads = 0;
  // Reads go on during a switch and must not end the switching state.
  bool _isSwitching = false;

  Future<void> _watchEventHandler(_HotspotWatchEvent event, Emitter<HotspotState> emit) => emit.forEach(
    _watchEnabled.execute(null),
    onData: (result) {
      final failure = result.getLeft().toNullable();
      if (failure != null && _failedReads == 0) _log.severe('Hotspot state read failed', failure.error, failure.stackTrace);
      _failedReads = failure == null ? 0 : _failedReads + 1;
      final isEnabled = failure != null && _failedReads < _maxFailedReads ? state.isEnabled : result.toNullable();
      return _isSwitching ? HotspotSwitchingState(isEnabled: isEnabled) : HotspotChangedState(isEnabled: isEnabled);
    },
  );

  Future<void> _switchEventHandler(HotspotSwitchEvent event, Emitter<HotspotState> emit) async {
    if (_isSwitching) return;
    _isSwitching = true;
    emit(HotspotSwitchingState(isEnabled: state.isEnabled));

    final result = await _setEnabled.execute(event.isEnabled);
    _isSwitching = false;
    emit(result.fold(_failedStateOf, (_) => HotspotChangedState(isEnabled: event.isEnabled)));
  }

  // Missing access and a locked phone are not logged: the user sees them and can fix them.
  HotspotState _failedStateOf(GDException failure) {
    if (failure is GDHotspotAccessException) return HotspotAccessMissingState(isEnabled: state.isEnabled);
    if (failure is! GDHotspotPhoneLockedException) _log.severe('Switching the hotspot failed', failure.error, failure.stackTrace);
    return HotspotSwitchErrorState(getMessage: failure.getMessage, isEnabled: state.isEnabled);
  }
}
