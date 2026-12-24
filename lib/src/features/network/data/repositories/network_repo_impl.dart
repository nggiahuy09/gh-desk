import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../base/gateway/platform/pigeon/network_api.g.dart';
import '../../../../../di/di.dart';
import '../../domain/entities/network_speed_entity.dart';
import '../../domain/repositories/network_repo.dart';
import '../datasources/network_platform_datasrc.dart';

final class NetworkRepositoryImpl extends NetworkRepository with GDRepository {
  final NetworkPlatformDatasource _platform = getIt.get<NetworkPlatformDatasource>();

  // Android answers from a cache up to 1 s old, so reading faster makes the speed jump between 0 and double.
  static const _readInterval = Duration(seconds: 2);

  @override
  Future<Either<GDException, int>> readMobileBytes({required DateTime from, required DateTime to}) => guard(() async {
    final usage = await _platform.readMobileUsage(from: from, to: to);
    return usage.rxBytes + usage.txBytes;
  });

  // Distinct after guarding, so the same speed after a failure is sent again.
  @override
  Stream<Either<GDException, NetworkSpeedEntity>> watchSpeed() {
    final meter = _SpeedMeter();
    return guardStream(_platform.watchCounters(_readInterval).expand((counters) => [?meter.measure(counters)])).distinct();
  }
}

// One per watched stream: turns the bytes since boot of two reads in a row into a speed.
final class _SpeedMeter {
  static int _bitsPerSecond(int bytes, int millis) => (bytes * 8 * 1000 / millis).round();

  // Reads further apart had the app hidden in between: their average says nothing about now.
  static const _maxGapMillis = 10000;
  // Reads closer than this (the app hidden and shown again) can both get the same cached bytes.
  static const _minGapMillis = 1500;

  PlatformTrafficCounters? _previous;

  // Null when there is nothing sound to compare; the speed before it then stays.
  NetworkSpeedEntity? measure(PlatformTrafficCounters counters) {
    final previous = _previous ??= counters;
    final elapsedMillis = counters.elapsedMillis - previous.elapsedMillis;
    // The next read then compares with the older one.
    if (elapsedMillis < _minGapMillis) return null;
    _previous = counters;
    if (elapsedMillis > _maxGapMillis) return null;

    // Only a network seen by both reads counts: one that just connected brings its bytes since boot with it.
    final previousByName = {for (final network in previous.interfaces) network.name: network};
    var rxBytes = 0;
    var txBytes = 0;
    for (final network in counters.interfaces) {
      final before = previousByName[network.name];
      if (before == null) continue;
      // Not cut off at 0 one by one: Android 11 and older can move bytes between the mobile and other sums, which cancels out here.
      rxBytes += network.rxBytes - before.rxBytes;
      txBytes += network.txBytes - before.txBytes;
    }
    // Android starts a network's count again when its interface is recreated.
    if (rxBytes < 0 || txBytes < 0) return null;
    return NetworkSpeedEntity(downBitsPerSecond: _bitsPerSecond(rxBytes, elapsedMillis), upBitsPerSecond: _bitsPerSecond(txBytes, elapsedMillis));
  }
}
