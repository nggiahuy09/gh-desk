import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alert_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alert_preferences_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_charge_limit_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_charge_state_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_health_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_hot_threshold_enum.dart';
import 'package:gh_deck/src/features/battery/domain/rules/battery_alert_tracker.dart';

const _defaults = BatteryAlertPreferencesEntity();

void main() {
  group('hot', () {
    // Judged on the whole degrees Home shows: 39.5 °C shows as 40°C.
    test('fires once when the shown temperature reaches the threshold, not again while it stays hot', () {
      final tracker = BatteryAlertTracker();

      expect(tracker.check(_battery(temperature: 39.4), _defaults), isEmpty);
      expect(tracker.check(_battery(temperature: 39.5), _defaults), [BatteryAlert.hot]);
      expect(tracker.check(_battery(temperature: 43.0), _defaults), isEmpty);
      expect(tracker.check(_battery(temperature: 40.5), _defaults), isEmpty);
    });

    test('fires again only after cooling 2 °C below the threshold', () {
      final tracker = BatteryAlertTracker()..check(_battery(temperature: 41.0), _defaults);

      expect(tracker.check(_battery(temperature: 37.5), _defaults), isEmpty);
      expect(tracker.check(_battery(temperature: 40.0), _defaults), isEmpty, reason: '37.5 shows as 38°C: not cooled enough to fire again');
      expect(tracker.check(_battery(temperature: 37.4), _defaults), isEmpty);
      expect(tracker.check(_battery(temperature: 40.2), _defaults), [BatteryAlert.hot]);
    });

    test('follows the threshold the user picked', () {
      const preferences = BatteryAlertPreferencesEntity(hotThreshold: BatteryHotThreshold.celsius45);
      final tracker = BatteryAlertTracker();

      expect(tracker.check(_battery(temperature: 44.4), preferences), isEmpty);
      expect(tracker.check(_battery(temperature: 44.5), preferences), [BatteryAlert.hot]);
    });

    test("fires on Android's overheat whatever the temperature, even with none reported", () {
      expect(BatteryAlertTracker().check(_battery(temperature: 30.0, health: BatteryHealth.overheat), _defaults), [BatteryAlert.hot]);
      expect(BatteryAlertTracker().check(_battery(temperature: null, health: BatteryHealth.overheat), _defaults), [BatteryAlert.hot]);
    });

    test('an unknown temperature neither fires nor counts as cooled', () {
      final tracker = BatteryAlertTracker()..check(_battery(temperature: 42.0), _defaults);

      expect(tracker.check(_battery(temperature: null), _defaults), isEmpty);
      expect(tracker.check(_battery(temperature: 41.0), _defaults), isEmpty);
    });

    test('switched off it never fires; switched on while hot it fires once', () {
      final tracker = BatteryAlertTracker();
      const off = BatteryAlertPreferencesEntity(isHotAlertOn: false);

      expect(tracker.check(_battery(temperature: 42.0), off), isEmpty);
      expect(tracker.check(_battery(temperature: 42.0), _defaults), [BatteryAlert.hot]);
      expect(tracker.check(_battery(temperature: 42.0), _defaults), isEmpty);
    });
  });

  group('charged', () {
    test('fires once when a plugged-in battery reaches the limit, not again while plugged in', () {
      final tracker = BatteryAlertTracker();

      expect(tracker.check(_battery(chargeState: BatteryChargeState.charging, level: 99), _defaults), isEmpty);
      expect(tracker.check(_battery(chargeState: BatteryChargeState.full, level: 100), _defaults), [BatteryAlert.charged]);
      expect(tracker.check(_battery(chargeState: BatteryChargeState.full, level: 100), _defaults), isEmpty);
      // A busy phone can drain a little on the charger; that is not a new charge.
      expect(tracker.check(_battery(chargeState: BatteryChargeState.charging, level: 97), _defaults), isEmpty);
      expect(tracker.check(_battery(chargeState: BatteryChargeState.full, level: 100), _defaults), isEmpty);
    });

    test('fires again after unplugging and charging up again', () {
      final tracker = BatteryAlertTracker()..check(_battery(chargeState: BatteryChargeState.full, level: 100), _defaults);

      expect(tracker.check(_battery(level: 99), _defaults), isEmpty);
      expect(tracker.check(_battery(chargeState: BatteryChargeState.full, level: 100), _defaults), [BatteryAlert.charged]);
    });

    test('at an 80% limit, a phone held at 80% by the system fires once', () {
      const preferences = BatteryAlertPreferencesEntity(chargeLimit: BatteryChargeLimit.percent80);
      final tracker = BatteryAlertTracker();

      expect(tracker.check(_battery(chargeState: BatteryChargeState.charging, level: 79), preferences), isEmpty);
      expect(tracker.check(_battery(chargeState: BatteryChargeState.charging, level: 80), preferences), [BatteryAlert.charged]);
      expect(tracker.check(_battery(chargeState: BatteryChargeState.notCharging, level: 80), preferences), isEmpty);
    });

    test('never fires on battery power, with no level, or with an unknown charge state', () {
      for (final battery in [
        _battery(level: 100),
        _battery(chargeState: BatteryChargeState.charging, level: null),
        _battery(chargeState: BatteryChargeState.unknown, level: 100),
      ]) {
        expect(BatteryAlertTracker().check(battery, _defaults), isEmpty, reason: '$battery');
      }
    });

    test('switched off it never fires', () {
      const off = BatteryAlertPreferencesEntity(isChargedAlertOn: false);

      expect(BatteryAlertTracker().check(_battery(chargeState: BatteryChargeState.full, level: 100), off), isEmpty);
    });
  });

  test('starts from the alerts raised before, and says what is raised now', () {
    final tracker = BatteryAlertTracker({BatteryAlert.hot, BatteryAlert.charged});

    expect(tracker.check(_battery(chargeState: BatteryChargeState.full, level: 100, temperature: 41.0), _defaults), isEmpty);
    expect(tracker.raised, {BatteryAlert.hot, BatteryAlert.charged});

    tracker.check(_battery(level: 99, temperature: 30.0), _defaults);
    expect(tracker.raised, isEmpty);
  });

  test('both fire from one reading, hot first', () {
    final battery = _battery(chargeState: BatteryChargeState.full, level: 100, temperature: 41.0);

    expect(BatteryAlertTracker().check(battery, _defaults), [BatteryAlert.hot, BatteryAlert.charged]);
  });

  test('a device with no battery never alerts', () {
    final battery = _battery(chargeState: BatteryChargeState.full, level: 100, temperature: 50.0, isPresent: false);

    expect(BatteryAlertTracker().check(battery, _defaults), isEmpty);
  });

  test('the thresholds read back from storage, and an unknown stored value is the default', () {
    expect(BatteryHotThreshold.fromStored(42), BatteryHotThreshold.celsius42);
    expect(BatteryHotThreshold.fromStored(41), BatteryHotThreshold.celsius40);
    expect(BatteryHotThreshold.fromStored(null), BatteryHotThreshold.celsius40);
    expect(BatteryChargeLimit.fromStored(80), BatteryChargeLimit.percent80);
    expect(BatteryChargeLimit.fromStored(85), BatteryChargeLimit.percent100);
    expect(BatteryChargeLimit.fromStored(null), BatteryChargeLimit.percent100);
  });
}

BatteryEntity _battery({
  BatteryChargeState chargeState = BatteryChargeState.discharging,
  BatteryHealth health = BatteryHealth.good,
  double? temperature = 31.0,
  int? level = 62,
  bool isPresent = true,
}) => BatteryEntity(chargeState: chargeState, health: health, fullAt: null, temperatureCelsius: temperature, level: level, isPresent: isPresent);
