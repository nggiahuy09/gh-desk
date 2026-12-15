import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_charge_state_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_health_enum.dart';
import 'package:gh_deck/src/features/battery/domain/repositories/battery_repo.dart';
import 'package:gh_deck/src/features/battery/presentation/blocs/battery/battery_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../../helpers/log_capture.dart';

const _battery = BatteryEntity(chargeState: BatteryChargeState.discharging, health: BatteryHealth.good, fullAt: null, temperatureCelsius: 31.0, level: 62, isPresent: true);
const _lower = BatteryEntity(chargeState: BatteryChargeState.discharging, health: BatteryHealth.good, fullAt: null, temperatureCelsius: 31.0, level: 61, isPresent: true);
final _failure = GDUnknownException(StateError('channel-error'), StackTrace.empty);

// Sends what the test adds; knows whether the bloc still listens.
final class _ManualBatteryRepository extends BatteryRepository {
  final _readings = StreamController<Either<GDException, BatteryEntity>>();

  bool get hasListener => _readings.hasListener;

  void add(Either<GDException, BatteryEntity> reading) => _readings.add(reading);

  @override
  Stream<Either<GDException, BatteryEntity>> watchBattery() => _readings.stream;
}

void main() {
  tearDown(getIt.reset);

  test('shows each reading, starting from loading', () async {
    final repository = _register();
    final bloc = BatteryBloc();
    addTearDown(bloc.close);
    expect(bloc.state, const BatteryLoadingState());
    final states = expectLater(bloc.stream, emitsInOrder([const BatteryLoadedState(battery: _battery), const BatteryLoadedState(battery: _lower)]));

    repository
      ..add(const Right(_battery))
      ..add(const Right(_lower));

    await states;
  });

  test('a failed read shows the battery as unavailable until a read works again', () async {
    final repository = _register();
    final bloc = BatteryBloc();
    addTearDown(bloc.close);
    final states = expectLater(
      bloc.stream,
      emitsInOrder([const BatteryLoadedState(battery: _battery), const BatteryUnavailableState(), const BatteryLoadedState(battery: _battery)]),
    );

    repository
      ..add(const Right(_battery))
      ..add(Left(_failure))
      ..add(const Right(_battery));

    await states;
  });

  test('logs the first failure of each run, not every failed read', () async {
    final records = captureLogs();
    final repository = _register();
    final bloc = BatteryBloc();
    addTearDown(bloc.close);

    repository
      ..add(Left(_failure))
      ..add(Left(_failure))
      ..add(Left(_failure))
      ..add(const Right(_battery))
      ..add(Left(_failure));
    await pumpEventQueue();

    final severe = records.where((record) => record.level == Level.SEVERE).toList();
    expect(severe, hasLength(2));
    expect(severe.first.message, 'Battery read failed');
    expect(severe.first.error, _failure.error);
  });

  test('stops watching once closed', () async {
    final repository = _register();
    final bloc = BatteryBloc();
    await pumpEventQueue();
    expect(repository.hasListener, isTrue);

    await bloc.close();
    expect(repository.hasListener, isFalse);
  });
}

_ManualBatteryRepository _register() {
  final repository = _ManualBatteryRepository();
  getIt.registerSingleton<BatteryRepository>(repository);
  return repository;
}
