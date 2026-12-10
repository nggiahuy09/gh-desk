import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/clock/data/datasources/clock_ticker_datasrc.dart';
import 'package:gh_deck/src/features/clock/data/repositories/clock_repo_impl.dart';
import 'package:gh_deck/src/features/clock/domain/entities/clock_precision_enum.dart';
import 'package:gh_deck/src/features/clock/domain/repositories/clock_repo.dart';
import 'package:gh_deck/src/features/clock/presentation/blocs/clock_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../helpers/log_capture.dart';

final _failure = GDUnknownException(StateError('timer'), StackTrace.empty);

// Sends what the test adds, so a failure can arrive between ticks.
final class _ManualClockRepository extends ClockRepository {
  final _ticks = StreamController<Either<GDException, DateTime>>();

  void add(Either<GDException, DateTime> tick) => _ticks.add(tick);

  @override
  Stream<Either<GDException, DateTime>> watchNow(ClockPrecision precision) => _ticks.stream;
}

void main() {
  // The ticker listens for app resumes, which needs a binding.
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(getIt.reset);

  test('shows the current minute, then each new one, and stops ticking once closed', () {
    _runBloc(DateTime(2026, 12, 8, 23, 59, 30), ClockPrecision.minute, (async, _, states) {
      expect(states, [ClockTickedState(now: DateTime(2026, 12, 8, 23, 59))]);

      async.elapse(const Duration(minutes: 1));
      expect(states, [ClockTickedState(now: DateTime(2026, 12, 8, 23, 59)), ClockTickedState(now: DateTime(2026, 12, 9))]);
    });
  });

  test('ticks every second at second precision', () {
    _runBloc(DateTime(2026, 12, 8, 9, 41, 59, 500), ClockPrecision.second, (async, bloc, _) {
      async.elapse(const Duration(seconds: 1));
      expect(bloc.state, ClockTickedState(now: DateTime(2026, 12, 8, 9, 42)));
    });
  });

  test('a failed tick shows an error and is logged; the next tick shows the time again', () async {
    final records = captureLogs();
    final repository = _ManualClockRepository();
    getIt.registerSingleton<ClockRepository>(repository);
    final bloc = ClockBloc(precision: ClockPrecision.minute);
    addTearDown(bloc.close);
    final states = expectLater(
      bloc.stream,
      emitsInOrder([const ClockTickErrorState(), ClockTickedState(now: DateTime(2026, 12, 8, 9, 42))]),
    );

    repository
      ..add(Left(_failure))
      ..add(Right(DateTime(2026, 12, 8, 9, 42)));

    await states;
    final record = records.singleWhere((record) => record.level == Level.SEVERE);
    expect(record.message, 'Clock failed to tick');
    expect(record.error, _failure.error);
  });
}

// The real ticker in fake time starting at start.
void _runBloc(DateTime start, ClockPrecision precision, void Function(FakeAsync async, ClockBloc bloc, List<ClockState> states) body) {
  fakeAsync((async) {
    getIt
      ..registerSingleton(const ClockTickerDatasource())
      ..registerSingleton<ClockRepository>(ClockRepositoryImpl());
    final states = <ClockState>[];
    final bloc = ClockBloc(precision: precision);
    final subscription = bloc.stream.listen(states.add);
    expect(bloc.state, const ClockLoadingState());
    async.flushMicrotasks();

    body.call(async, bloc, states);

    unawaited(bloc.close());
    unawaited(subscription.cancel());
    async.flushMicrotasks();
    expect(async.pendingTimers, isEmpty);
  }, initialTime: start);
}
