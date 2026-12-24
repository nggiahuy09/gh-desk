import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/network/domain/entities/mobile_data_usage_entity.dart';
import 'package:gh_deck/src/features/network/domain/entities/network_speed_entity.dart';
import 'package:gh_deck/src/features/network/domain/repositories/network_repo.dart';

// The network drawn on the design canvas: 48.2 Mb/s down, 1.4 GB today and 38 GB this month, in the 1024-based units Android Settings uses.
const designNetworkSpeed = NetworkSpeedEntity(downBitsPerSecond: 48200000, upBitsPerSecond: 4100000);
const designMobileDataUsage = MobileDataUsageEntity(monthBytes: 40802189312, todayBytes: 1503238554);

// Sends its first speed on listen and then only what the test sends; the usage changes at the next read (a clock tick).
final class FakeNetworkRepository extends NetworkRepository {
  FakeNetworkRepository({
    Either<GDException, NetworkSpeedEntity>? firstSpeed = const Right(designNetworkSpeed),
    Either<GDException, MobileDataUsageEntity> usage = const Right(designMobileDataUsage),
  }) : _firstSpeed = firstSpeed,
       _usage = usage;

  final Either<GDException, NetworkSpeedEntity>? _firstSpeed;
  final _speeds = StreamController<Either<GDException, NetworkSpeedEntity>>.broadcast();

  Either<GDException, MobileDataUsageEntity> _usage;

  bool get isSpeedWatched => _speeds.hasListener;

  void answerUsage(MobileDataUsageEntity usage) => _usage = Right(usage);

  // Every read from now on fails, until answerUsage().
  void failUsage(GDException failure) => _usage = Left(failure);

  void sendSpeed(Either<GDException, NetworkSpeedEntity> speed) => _speeds.add(speed);

  // A range longer than any day, even one with a clock change, is the month.
  @override
  Future<Either<GDException, int>> readMobileBytes({required DateTime from, required DateTime to}) async =>
      _usage.map((usage) => to.difference(from) > const Duration(days: 2) ? usage.monthBytes : usage.todayBytes);

  @override
  Stream<Either<GDException, NetworkSpeedEntity>> watchSpeed() async* {
    final firstSpeed = _firstSpeed;
    if (firstSpeed != null) yield firstSpeed;
    yield* _speeds.stream;
  }
}

// What GDInjection provides to the NetworkBloc on Home; reset after the test.
void registerNetworkRepository([FakeNetworkRepository? repository]) {
  getIt.registerSingleton<NetworkRepository>(repository ?? FakeNetworkRepository());
  addTearDown(getIt.reset);
}
