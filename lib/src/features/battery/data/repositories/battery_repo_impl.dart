import 'package:clock/clock.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../base/gateway/platform/pigeon/battery_api.g.dart';
import '../../../../../di/di.dart';
import '../../domain/entities/battery_entity.dart';
import '../../domain/repositories/battery_repo.dart';
import '../datasources/battery_platform_datasrc.dart';
import 'battery_charge_estimator.dart';
import 'battery_repo_mapper.dart';

final class BatteryRepositoryImpl extends BatteryRepository with GDRepository {
  final BatteryPlatformDatasource _platform = getIt.get<BatteryPlatformDatasource>();

  static Duration _nextReadIn(PlatformBatterySnapshot? snapshot) => snapshot?.chargeState.isCharging ?? false ? _chargingReadInterval : _idleReadInterval;

  // Android's estimate first; the rate seen across reads when it has none (no estimate yet, Android 8 or older, other platforms).
  // Rounded to the minute, as shown, so a value that moves by seconds on each read is not sent again.
  static BatteryEntity _toDomain(PlatformBatterySnapshot snapshot, BatteryChargeEstimator estimator) {
    final now = clock.now();
    final isCharging = snapshot.chargeState.isCharging;
    final estimated = estimator.estimateFullAt(now: now, level: snapshot.level, isCharging: isCharging);
    final remainingMillis = snapshot.chargeTimeRemainingMillis;
    final fullAt = !isCharging ? null : (remainingMillis == null ? estimated : now.add(Duration(milliseconds: remainingMillis)));
    return snapshot.toDomain(fullAt == null ? null : _toMinute(fullAt));
  }

  static DateTime _toMinute(DateTime time) {
    final rounded = time.add(const Duration(seconds: 30));
    return DateTime(rounded.year, rounded.month, rounded.day, rounded.hour, rounded.minute);
  }

  // Reading often while charging keeps the level and the full time current; otherwise the battery changes slowly.
  static const _chargingReadInterval = Duration(seconds: 5);
  static const _idleReadInterval = Duration(seconds: 15);

  @override
  Stream<Either<GDException, BatteryEntity>> watchBattery() {
    final estimator = BatteryChargeEstimator();
    // Distinct after guarding, so the same reading after a failure is sent again.
    return guardStream(_platform.watch(_nextReadIn).map((snapshot) => _toDomain(snapshot, estimator))).distinct();
  }
}
