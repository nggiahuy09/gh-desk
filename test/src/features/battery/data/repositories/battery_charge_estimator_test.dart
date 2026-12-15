import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/src/features/battery/data/repositories/battery_charge_estimator.dart';

final _start = DateTime(2026, 12, 8, 9, 41);

void main() {
  test('needs a rise of two percents before it estimates', () {
    final estimator = BatteryChargeEstimator();
    expect(_read(estimator, Duration.zero, 60), isNull);
    expect(_read(estimator, const Duration(minutes: 1), 61), isNull);
    expect(_read(estimator, const Duration(minutes: 2), 62), isNull);
    // 61% → 63% in 2 min: 1 min per percent, 37 to go from 09:44.
    expect(_read(estimator, const Duration(minutes: 3), 63), DateTime(2026, 12, 8, 10, 21));
  });

  test('counts from the moment each percent is first seen, not from the reads in between', () {
    final estimator = BatteryChargeEstimator();
    _read(estimator, Duration.zero, 80);
    _read(estimator, const Duration(seconds: 30), 81);
    _read(estimator, const Duration(seconds: 50), 81);
    _read(estimator, const Duration(seconds: 90), 82);
    // 81% → 83% in 2 min, 17 to go.
    expect(_read(estimator, const Duration(seconds: 150), 83), _start.add(const Duration(seconds: 150 + 17 * 60)));
  });

  test('keeps the estimate between rises', () {
    final estimator = BatteryChargeEstimator();
    for (final (minute, level) in [(0, 50), (1, 51), (2, 52), (3, 53)]) {
      _read(estimator, Duration(minutes: minute), level);
    }
    expect(_read(estimator, const Duration(minutes: 3, seconds: 40), 53), DateTime(2026, 12, 8, 10, 31));
  });

  test('follows the recent rate once older rises fall out of 20 minutes', () {
    final estimator = BatteryChargeEstimator();
    _read(estimator, Duration.zero, 20);
    // Fast charge: a percent a minute up to 30%.
    for (var minute = 1; minute <= 10; minute++) {
      _read(estimator, Duration(minutes: minute), 20 + minute);
    }
    // Then a weak charger: a percent every 5 minutes.
    DateTime? estimate;
    for (var step = 1; step <= 8; step++) {
      estimate = _read(estimator, Duration(minutes: 10 + step * 5), 30 + step);
    }
    // Only the rises from 30 to 50 min (34% → 38%) are left: 5 min per percent, 62 to go from 50 min.
    expect(estimate, _start.add(const Duration(minutes: 50 + 62 * 5)));
  });

  test('a slow charger keeps its last three rises however old', () {
    final estimator = BatteryChargeEstimator();
    for (final (minute, level) in [(0, 40), (15, 41), (45, 42), (75, 43)]) {
      _read(estimator, Duration(minutes: minute), level);
    }
    // 41% → 43% in an hour: 30 min per percent, 57 to go from 75 min.
    expect(_read(estimator, const Duration(minutes: 80), 43), _start.add(const Duration(minutes: 75 + 57 * 30)));
  });

  test('starts again after charging stops, the level drops or is not reported', () {
    final interruptions = <String, void Function(BatteryChargeEstimator estimator)>{
      'charging stops': (estimator) => estimator.reset(),
      'the level drops': (estimator) => expect(estimator.estimateFullAt(_start.add(const Duration(minutes: 4)), 51), isNull),
      'no level': (estimator) => expect(estimator.estimateFullAt(_start.add(const Duration(minutes: 4)), null), isNull),
    };
    for (final MapEntry(key: name, value: interrupt) in interruptions.entries) {
      final estimator = BatteryChargeEstimator();
      for (final (minute, level) in [(0, 50), (1, 51), (2, 52), (3, 53)]) {
        _read(estimator, Duration(minutes: minute), level);
      }
      interrupt.call(estimator);
      expect(_read(estimator, const Duration(minutes: 5), 54), isNull, reason: name);
      expect(_read(estimator, const Duration(minutes: 6), 55), isNull, reason: name);
    }
  });

  test('gives nothing at 100%', () {
    final estimator = BatteryChargeEstimator();
    for (final (minute, level) in [(0, 97), (1, 98), (2, 99)]) {
      _read(estimator, Duration(minutes: minute), level);
    }
    expect(_read(estimator, const Duration(minutes: 3), 100), isNull);
  });
}

DateTime? _read(BatteryChargeEstimator estimator, Duration sinceStart, int level) => estimator.estimateFullAt(_start.add(sinceStart), level);
