import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/clock/domain/entities/clock_precision_enum.dart';
import 'package:gh_deck/src/features/clock/domain/repositories/clock_repo.dart';

// The time drawn on the design canvas: Tuesday 8 December 2026, 09:41.
final DateTime designNow = DateTime(2026, 12, 8, 9, 41);

// Sends now on listen and then only what the test adds, so a screen's time never depends on the real clock.
final class FakeClockRepository extends ClockRepository {
  FakeClockRepository([DateTime? now]) : _now = now ?? designNow;

  final _ticks = StreamController<Either<GDException, DateTime>>.broadcast();
  final DateTime _now;

  void tick(DateTime now) => _ticks.add(Right(now));

  void emitFailure(GDException failure) => _ticks.add(Left(failure));

  @override
  Stream<Either<GDException, DateTime>> watchNow(ClockPrecision precision) async* {
    yield Right(_now);
    yield* _ticks.stream;
  }
}

// What GDInjection provides to the ClockBloc on Home; reset after the test.
void registerClockRepository([FakeClockRepository? repository]) {
  getIt.registerSingleton<ClockRepository>(repository ?? FakeClockRepository());
  addTearDown(getIt.reset);
}
