import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/hotspot/presentation/blocs/hotspot_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../helpers/fake_hotspot_repo.dart';
import '../../../../../helpers/log_capture.dart';

final _error = StateError('refused');

void main() {
  test('follows what Android reports, starting from loading', () async {
    final (:bloc, :hotspot) = _start();
    expect(bloc.state, const HotspotLoadingState());

    await pumpEventQueue();
    expect(bloc.state, const HotspotChangedState(isEnabled: false));

    hotspot.sendRead(const Right(true));
    await pumpEventQueue();
    expect(bloc.state, const HotspotChangedState(isEnabled: true));
  });

  test('failed reads keep the last state until the third in a row, and only the first of a run is logged', () async {
    final logs = captureLogs();
    final (:bloc, :hotspot) = _start();
    await pumpEventQueue();

    hotspot
      ..sendRead(const Right(true))
      ..sendRead(Left(GDUnknownException(_error, StackTrace.empty)))
      ..sendRead(Left(GDUnknownException(_error, StackTrace.empty)));
    await pumpEventQueue();
    expect(bloc.state, const HotspotChangedState(isEnabled: true));

    hotspot.sendRead(Left(GDUnknownException(_error, StackTrace.empty)));
    await pumpEventQueue();
    expect(bloc.state, const HotspotChangedState());
    expect(_severe(logs), ['Hotspot state read failed']);

    hotspot
      ..sendRead(const Right(true))
      ..sendRead(Left(GDUnknownException(_error, StackTrace.empty)));
    await pumpEventQueue();
    expect(bloc.state, const HotspotChangedState(isEnabled: true));
    expect(_severe(logs), hasLength(2));
  });

  test('switches, and shows the new state without waiting for the next read', () async {
    final (:bloc, :hotspot) = _start();
    await pumpEventQueue();

    bloc.add(const HotspotSwitchEvent(isEnabled: true));
    await pumpEventQueue();
    expect(bloc.state, const HotspotSwitchingState(isEnabled: false));

    hotspot.finishSwitch();
    await pumpEventQueue();
    expect(bloc.state, const HotspotChangedState(isEnabled: true));
    expect(hotspot.switches, [true]);
  });

  test('a read during a switch does not end it, and a second tap is ignored', () async {
    final (:bloc, :hotspot) = _start();
    await pumpEventQueue();

    bloc.add(const HotspotSwitchEvent(isEnabled: true));
    await pumpEventQueue();
    hotspot.sendRead(const Right(true));
    bloc.add(const HotspotSwitchEvent(isEnabled: false));
    await pumpEventQueue();
    expect(bloc.state, const HotspotSwitchingState(isEnabled: true));
    expect(hotspot.switches, [true]);

    hotspot.finishSwitch();
    await pumpEventQueue();
    bloc.add(const HotspotSwitchEvent(isEnabled: false));
    await pumpEventQueue();
    expect(hotspot.switches, [true, false]);
  });

  test('missing access asks for the guide each time and is not logged', () async {
    final logs = captureLogs();
    final (:bloc, :hotspot) = _start();
    await pumpEventQueue();
    final states = <HotspotState>[];
    final subscription = bloc.stream.listen(states.add);
    addTearDown(subscription.cancel);

    for (var attempt = 0; attempt < 2; attempt++) {
      bloc.add(const HotspotSwitchEvent(isEnabled: true));
      await pumpEventQueue();
      hotspot.finishSwitch(Left(GDHotspotAccessException(_error, StackTrace.empty)));
      await pumpEventQueue();
    }
    expect(states, const [
      HotspotSwitchingState(isEnabled: false),
      HotspotAccessMissingState(isEnabled: false),
      HotspotSwitchingState(isEnabled: false),
      HotspotAccessMissingState(isEnabled: false),
    ]);
    expect(_severe(logs), isEmpty);
  });

  test('any other failure keeps the state and carries its message until the next read', () async {
    final logs = captureLogs();
    final (:bloc, :hotspot) = _start();
    await pumpEventQueue();

    bloc.add(const HotspotSwitchEvent(isEnabled: true));
    await pumpEventQueue();
    hotspot.finishSwitch(Left(GDHotspotSwitchLockedException(_error, StackTrace.empty)));
    await pumpEventQueue();
    final strings = lookupGDLocalizations(const Locale('en'));
    expect(
      bloc.state,
      isA<HotspotSwitchErrorState>()
          .having((state) => state.isEnabled, 'isEnabled', isFalse)
          .having((state) => state.getMessage.call(strings), 'message', strings.appHotspotSwitchLockedError),
    );
    expect(_severe(logs), ['Switching the hotspot failed']);

    hotspot.sendRead(const Right(false));
    await pumpEventQueue();
    expect(bloc.state, const HotspotChangedState(isEnabled: false));
  });

  test('a locked phone shows its message and is not logged', () async {
    final logs = captureLogs();
    final (:bloc, :hotspot) = _start();
    await pumpEventQueue();

    bloc.add(const HotspotSwitchEvent(isEnabled: true));
    await pumpEventQueue();
    hotspot.finishSwitch(Left(GDHotspotPhoneLockedException(_error, StackTrace.empty)));
    await pumpEventQueue();
    expect(bloc.state, isA<HotspotSwitchErrorState>());
    expect(_severe(logs), isEmpty);
  });

  test('stops watching once closed, also during a switch', () async {
    final (:bloc, :hotspot) = _start();
    await pumpEventQueue();
    expect(hotspot.isWatched, isTrue);

    bloc.add(const HotspotSwitchEvent(isEnabled: true));
    await pumpEventQueue();
    final closed = bloc.close();
    hotspot.finishSwitch();
    await closed;
    expect(hotspot.isWatched, isFalse);
  });
}

({HotspotBloc bloc, FakeHotspotRepository hotspot}) _start() {
  final hotspot = FakeHotspotRepository();
  registerHotspotRepository(hotspot);
  final bloc = HotspotBloc();
  addTearDown(bloc.close);
  return (bloc: bloc, hotspot: hotspot);
}

List<String> _severe(List<LogRecord> logs) => [
  for (final record in logs)
    if (record.level == Level.SEVERE) record.message,
];
