import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:logging/logging.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../di/di.dart';
import '../../../../shared/helpers/bloc/gd_event_transformers.dart';
import '../../domain/entities/keep_alive_status.dart';
import '../../domain/repositories/keep_alive_repo.dart';
import '../../domain/usecases/perform_keep_alive_action_uc.dart';
import '../../domain/usecases/read_keep_alive_uc.dart';

part 'keep_alive_event.dart';
part 'keep_alive_state.dart';

final class KeepAliveBloc extends Bloc<KeepAliveEvent, KeepAliveState> {
  KeepAliveBloc() : super(const KeepAliveReadyState(null, showAutoStartFallback: false)) {
    on<KeepAliveEvent>(_handleEvent, transformer: sequential());
    add(const KeepAliveRefreshEvent());
  }

  final _performAction = PerformKeepAliveActionUseCase(getIt.get<KeepAliveRepository>());
  final _readStatus = ReadKeepAliveUseCase(getIt.get<KeepAliveRepository>());

  static final _log = Logger('KeepAlive');

  KeepAliveEvent? _failedEvent;

  Future<void> _handleEvent(KeepAliveEvent event, Emitter<KeepAliveState> emit) async {
    final operation = event is KeepAliveRetryEvent ? _failedEvent : event;
    if (operation == null || emit.isDone) return;

    final action = switch (operation) {
      KeepAliveOpenAutoStartEvent() => const OpenAutoStartAction(),
      KeepAliveOpenBatterySettingsEvent() => const OpenBatterySettingsAction(),
      KeepAliveConfirmStepEvent(:final step, :final confirmed) => ConfirmKeepAliveStepAction(step, confirmed: confirmed),
      KeepAliveLeaveEvent() => const DismissKeepAliveIntroAction(),
      KeepAliveRefreshEvent() || KeepAliveRetryEvent() => null,
    };

    if (action == null) {
      await _refresh(emit);
      return;
    }

    final status = state.status;
    final showFallback = state.showAutoStartFallback;
    emit(KeepAliveBusyState(status, showAutoStartFallback: showFallback));
    final result = await _performAction.execute(action);
    if (emit.isDone) return;

    final outcome = result.fold(
      (error) {
        _reportFailure(operation, error, emit);
        return null;
      },
      (outcome) => outcome,
    );

    switch (outcome) {
      case null:
        return;
      case KeepAliveActionResult.introDismissed:
        _failedEvent = null;
        emit(KeepAliveExitState(status, showAutoStartFallback: showFallback));
      case KeepAliveActionResult.stepConfirmed:
        _failedEvent = null;
        await _refresh(emit);
      case KeepAliveActionResult.autoStartOpened || KeepAliveActionResult.autoStartFallback || KeepAliveActionResult.batterySettingsOpened:
        _failedEvent = null;
        emit(
          KeepAliveReadyState(
            status,
            showAutoStartFallback: outcome == KeepAliveActionResult.batterySettingsOpened ? showFallback : outcome == KeepAliveActionResult.autoStartFallback,
          ),
        );
    }
  }

  Future<void> _refresh(Emitter<KeepAliveState> emit) async {
    final result = await _readStatus.execute(unit);
    if (emit.isDone) return;
    final showFallback = state.showAutoStartFallback;
    result.fold(
      (error) => _reportFailure(_failedEvent ?? const KeepAliveRefreshEvent(), error, emit),
      (status) {
        if (_failedEvent is KeepAliveRefreshEvent) _failedEvent = null;
        emit(_failedEvent == null ? KeepAliveReadyState(status, showAutoStartFallback: showFallback) : KeepAliveErrorState(status, showAutoStartFallback: showFallback));
      },
    );
  }

  void _reportFailure(KeepAliveEvent operation, GDException error, Emitter<KeepAliveState> emit) {
    _log.warning('Keep-alive operation failed', error);
    _failedEvent = operation;
    emit(KeepAliveErrorState(state.status, showAutoStartFallback: state.showAutoStartFallback));
  }
}
