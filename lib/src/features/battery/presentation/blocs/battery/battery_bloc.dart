import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../../di/di.dart';
import '../../../domain/entities/battery_entity.dart';
import '../../../domain/repositories/battery_repo.dart';
import '../../../domain/usecases/watch_battery_uc.dart';

part 'battery_event.dart';
part 'battery_state.dart';

// The phone's battery while the bloc is open, read as BatteryRepository paces it.
final class BatteryBloc extends Bloc<BatteryEvent, BatteryState> {
  BatteryBloc() : super(const BatteryLoadingState()) {
    on<_BatteryWatchEvent>(_watchEventHandler);

    add(const _BatteryWatchEvent());
  }

  final _watchBattery = WatchBatteryUseCase(getIt.get<BatteryRepository>());

  static final _log = Logger('Battery');

  // Only the first failure of a run is logged: a phone with no battery API (iOS for now) fails on every read.
  bool _isFailing = false;

  // A failed read shows the battery as unavailable until a read works again.
  Future<void> _watchEventHandler(_BatteryWatchEvent event, Emitter<BatteryState> emit) => emit.forEach(
    _watchBattery.execute(null),
    onData: (result) => result.fold(
      (failure) {
        if (!_isFailing) _log.severe('Battery read failed', failure.error, failure.stackTrace);
        _isFailing = true;
        return const BatteryUnavailableState();
      },
      (battery) {
        _isFailing = false;
        return BatteryLoadedState(battery: battery);
      },
    ),
  );
}
