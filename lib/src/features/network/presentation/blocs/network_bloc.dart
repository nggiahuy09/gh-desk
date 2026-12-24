import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../di/di.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../clock/domain/repositories/clock_repo.dart';
import '../../domain/entities/mobile_data_usage_entity.dart';
import '../../domain/entities/network_speed_entity.dart';
import '../../domain/repositories/network_repo.dart';
import '../../domain/usecases/watch_mobile_data_usage_uc.dart';
import '../../domain/usecases/watch_network_speed_uc.dart';

part 'network_event.dart';
part 'network_state.dart';

// The network speed and the mobile data used, watched side by side: each one changes only its own part of the state.
final class NetworkBloc extends Bloc<NetworkEvent, NetworkState> {
  NetworkBloc() : super(const NetworkLoadingState()) {
    on<_NetworkSpeedWatchEvent>(_speedWatchEventHandler);
    on<_NetworkUsageWatchEvent>(_usageWatchEventHandler);

    add(const _NetworkSpeedWatchEvent());
    add(const _NetworkUsageWatchEvent());
  }

  final _watchSpeed = WatchNetworkSpeedUseCase(getIt.get<NetworkRepository>());
  final _watchUsage = WatchMobileDataUsageUseCase(getIt.get<ClockRepository>(), getIt.get<NetworkRepository>());

  static final _log = Logger('Network');

  // Only the first failure of a run is logged: both are read again and again.
  bool _isSpeedFailing = false;
  bool _isUsageFailing = false;

  Future<void> _speedWatchEventHandler(_NetworkSpeedWatchEvent event, Emitter<NetworkState> emit) => emit.forEach(
    _watchSpeed.execute(null),
    onData: (result) {
      final failure = result.getLeft().toNullable();
      if (failure != null && !_isSpeedFailing) _log.severe('Network speed read failed', failure.error, failure.stackTrace);
      _isSpeedFailing = failure != null;
      return NetworkChangedState(speed: result.toNullable(), usage: state.usage, usageErrorReason: state.usageErrorReason);
    },
  );

  // Missing usage access is not logged: the user sees it and can grant it.
  Future<void> _usageWatchEventHandler(_NetworkUsageWatchEvent event, Emitter<NetworkState> emit) => emit.forEach(
    _watchUsage.execute(null),
    onData: (result) {
      final failure = result.getLeft().toNullable();
      final reason = failure == null ? null : NetworkUsageErrorReason.fromFailure(failure);
      final isFailing = reason == NetworkUsageErrorReason.unavailable;
      if (isFailing && !_isUsageFailing) _log.severe('Mobile data usage read failed', failure?.error, failure?.stackTrace);
      _isUsageFailing = isFailing;
      return NetworkChangedState(speed: state.speed, usage: result.toNullable(), usageErrorReason: reason);
    },
  );
}
