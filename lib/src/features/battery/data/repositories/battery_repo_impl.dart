import 'package:clock/clock.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../base/gateway/platform/pigeon/battery_api.g.dart';
import '../../../../../di/di.dart';
import '../../domain/entities/battery_entity.dart';
import '../../domain/repositories/battery_repo.dart';
import '../datasources/platform/battery_platform_datasrc.dart';
import 'battery_charge_estimator.dart';
import 'battery_repo_mapper.dart';

final class BatteryRepositoryImpl extends BatteryRepository with GDRepository {
  final BatteryPlatformDatasource _platform = getIt.get<BatteryPlatformDatasource>();

  static Duration _nextReadIn(PlatformBatterySnapshot? snapshot) => snapshot?.chargeState.isCharging ?? false ? _chargingReadInterval : _idleReadInterval;

  // Rounded to the minute, as shown, so a value that moves by seconds on each read is not sent again.
  static BatteryEntity _toDomain(PlatformBatterySnapshot snapshot, _FullAtTracker tracker) {
    final fullAt = tracker.fullAt(clock.now(), snapshot);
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
    final tracker = _FullAtTracker();
    // Distinct after guarding, so the same reading after a failure is sent again.
    return guardStream(_platform.watch(_nextReadIn).map((snapshot) => _toDomain(snapshot, tracker))).distinct();
  }
}

// One per watched stream. Android's estimate first, else the rate seen across reads (no estimate yet, Android 8 or older,
// other platforms). Android's last estimate is kept through reads without one until charging stops, so the time does not
// switch source on a ROM that answers only some reads.
final class _FullAtTracker {
  final _estimator = BatteryChargeEstimator();

  DateTime? _lastAndroidFullAt;

  DateTime? fullAt(DateTime now, PlatformBatterySnapshot snapshot) {
    if (!snapshot.chargeState.isCharging) {
      _estimator.reset();
      _lastAndroidFullAt = null;
      return null;
    }
    final estimated = _estimator.estimateFullAt(now, snapshot.level);
    // At 100% some phones still report charging while they top up: there is no full time left to show.
    if ((snapshot.level ?? 0) >= 100) {
      _lastAndroidFullAt = null;
      return null;
    }
    final remainingMillis = snapshot.chargeTimeRemainingMillis;
    if (remainingMillis != null) _lastAndroidFullAt = now.add(Duration(milliseconds: remainingMillis));
    return _lastAndroidFullAt ?? estimated;
  }
}
