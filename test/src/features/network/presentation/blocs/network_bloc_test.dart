import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/src/features/network/domain/entities/network_speed_entity.dart';
import 'package:gh_deck/src/features/network/presentation/blocs/network_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../helpers/fake_clock_repo.dart';
import '../../../../../helpers/fake_network_repo.dart';
import '../../../../../helpers/log_capture.dart';

const _faster = NetworkSpeedEntity(downBitsPerSecond: 96000000, upBitsPerSecond: 8000000);
final _failure = GDUnknownException(StateError('channel-error'), StackTrace.empty);
final _accessMissing = GDUsageAccessException(StateError('usageAccessDenied'), StackTrace.empty);

void main() {
  test('holds the speed and the usage, starting from loading', () async {
    final (:bloc, clock: _, network: _) = _start(FakeNetworkRepository());
    expect(bloc.state, const NetworkLoadingState());

    await pumpEventQueue();
    expect(bloc.state, const NetworkChangedState(speed: designNetworkSpeed, usage: designMobileDataUsage));
  });

  test('the usage shows before the first speed', () async {
    final (:bloc, clock: _, network: _) = _start(FakeNetworkRepository(firstSpeed: null));
    await pumpEventQueue();

    expect(bloc.state, const NetworkChangedState(usage: designMobileDataUsage));
  });

  test('a new speed keeps the usage, and a failed one takes only the speed away', () async {
    final (:bloc, clock: _, :network) = _start(FakeNetworkRepository());
    await pumpEventQueue();

    network.sendSpeed(const Right(_faster));
    await pumpEventQueue();
    expect(bloc.state, const NetworkChangedState(speed: _faster, usage: designMobileDataUsage));

    network.sendSpeed(Left(_failure));
    await pumpEventQueue();
    expect(bloc.state, const NetworkChangedState(usage: designMobileDataUsage));
  });

  test('without usage access the speed still shows, and the usage comes once access is granted', () async {
    final logs = captureLogs();
    final (:bloc, :clock, :network) = _start(FakeNetworkRepository(usage: Left(_accessMissing)));
    await pumpEventQueue();
    expect(bloc.state, const NetworkChangedState(speed: designNetworkSpeed, usageErrorReason: NetworkUsageErrorReason.accessMissing));
    expect(logs.where((record) => record.level >= Level.WARNING), isEmpty);

    // A new speed keeps the reason.
    network.sendSpeed(const Right(_faster));
    await pumpEventQueue();
    expect(bloc.state, const NetworkChangedState(speed: _faster, usageErrorReason: NetworkUsageErrorReason.accessMissing));

    network.answerUsage(designMobileDataUsage);
    clock.tick(designNow);
    await pumpEventQueue();
    expect(bloc.state, const NetworkChangedState(speed: _faster, usage: designMobileDataUsage));
  });

  test('logs the first failure of each run, not every failed read', () async {
    final logs = captureLogs();
    final (bloc: _, :clock, :network) = _start(FakeNetworkRepository(firstSpeed: Left(_failure), usage: Left(_failure)));
    await pumpEventQueue();
    // A new failure each time, as Android gives, so the use case does not drop it as a repeat.
    network
      ..sendSpeed(Left(_failure))
      ..failUsage(GDUnknownException(StateError('again'), StackTrace.empty));
    clock.tick(designNow.add(const Duration(minutes: 1)));
    await pumpEventQueue();
    expect(_severe(logs), unorderedEquals(['Network speed read failed', 'Mobile data usage read failed']));

    network
      ..sendSpeed(const Right(designNetworkSpeed))
      ..answerUsage(designMobileDataUsage);
    clock.tick(designNow.add(const Duration(minutes: 2)));
    await pumpEventQueue();
    network
      ..sendSpeed(Left(_failure))
      ..failUsage(_failure);
    clock.tick(designNow.add(const Duration(minutes: 3)));
    await pumpEventQueue();
    expect(_severe(logs), hasLength(4));
  });

  test('stops watching once closed', () async {
    final (:bloc, clock: _, :network) = _start(FakeNetworkRepository());
    await pumpEventQueue();
    expect(network.isSpeedWatched, isTrue);

    await bloc.close();
    expect(network.isSpeedWatched, isFalse);
  });
}

({NetworkBloc bloc, FakeClockRepository clock, FakeNetworkRepository network}) _start(FakeNetworkRepository network) {
  final clock = FakeClockRepository();
  registerClockRepository(clock);
  registerNetworkRepository(network);
  final bloc = NetworkBloc();
  addTearDown(bloc.close);
  return (bloc: bloc, clock: clock, network: network);
}

List<String> _severe(List<LogRecord> logs) => [
  for (final record in logs)
    if (record.level == Level.SEVERE) record.message,
];
