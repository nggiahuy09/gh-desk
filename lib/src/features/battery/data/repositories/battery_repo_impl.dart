import 'dart:async';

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
  // One poll for every watcher (the Home row and the alerts), so the battery is read once per interval, not once per watcher.
  late final _readings = _SharedLatest<Either<GDException, BatteryEntity>>(_poll);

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
  Stream<Either<GDException, BatteryEntity>> watchBattery() => _readings.stream;

  Stream<Either<GDException, BatteryEntity>> _poll() {
    final tracker = _FullAtTracker();
    // Distinct after guarding, so the same reading after a failure is sent again.
    return guardStream(_platform.watch(_nextReadIn).map((snapshot) => _toDomain(snapshot, tracker))).distinct();
  }
}

// Shares one subscription to the source among all listeners: the first listener starts it, a later one gets the latest value
// at once, and the last one to cancel stops it, so the next listener starts afresh.
final class _SharedLatest<T> {
  _SharedLatest(this._source);

  final Stream<T> Function() _source;
  final _listeners = <MultiStreamController<T>>{};

  StreamSubscription<T>? _subscription;
  T? _latest;
  bool _hasLatest = false;

  Stream<T> get stream => Stream<T>.multi(_onListen);

  void _onListen(MultiStreamController<T> listener) {
    final latest = _latest;
    if (_hasLatest && latest is T) listener.add(latest);
    _listeners.add(listener);
    listener.onCancel = () => _onCancel(listener);
    _subscription ??= _source.call().listen(_onData, onError: _onError);
  }

  void _onData(T value) {
    _latest = value;
    _hasLatest = true;
    for (final listener in [..._listeners]) {
      listener.add(value);
    }
  }

  void _onError(Object error, StackTrace stackTrace) {
    for (final listener in [..._listeners]) {
      listener.addError(error, stackTrace);
    }
  }

  Future<void>? _onCancel(MultiStreamController<T> listener) {
    _listeners.remove(listener);
    if (_listeners.isNotEmpty) return null;
    final cancelled = _subscription?.cancel();
    _subscription = null;
    _latest = null;
    _hasLatest = false;
    return cancelled;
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
