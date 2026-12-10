import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../di/di.dart';
import '../../domain/entities/clock_precision_enum.dart';
import '../../domain/repositories/clock_repo.dart';
import '../../domain/usecases/watch_clock_uc.dart';

part 'clock_event.dart';
part 'clock_state.dart';

// The current time for a clock on screen, ticking at the given precision while the bloc is open.
final class ClockBloc extends Bloc<ClockEvent, ClockState> {
  ClockBloc({required ClockPrecision precision}) : super(const ClockLoadingState()) {
    on<_ClockWatchEvent>(_watchEventHandler);

    add(_ClockWatchEvent(precision));
  }

  final _watchClock = WatchClockUseCase(getIt.get<ClockRepository>());

  static final _log = Logger('Clock');

  // A failed tick shows the error until the next tick, which reads the time afresh.
  Future<void> _watchEventHandler(_ClockWatchEvent event, Emitter<ClockState> emit) => emit.forEach(
    _watchClock.execute(event.precision),
    onData: (result) => result.fold(
      (failure) {
        _log.severe('Clock failed to tick', failure.error, failure.stackTrace);
        return const ClockTickErrorState();
      },
      (now) => ClockTickedState(now: now),
    ),
  );
}
