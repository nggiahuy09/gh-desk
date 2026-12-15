import '../entities/battery_alert_enum.dart';
import '../entities/battery_alert_preferences_entity.dart';
import '../entities/battery_charge_state_enum.dart';
import '../entities/battery_entity.dart';
import '../entities/battery_health_enum.dart';

// Decides which alerts a reading raises. Each fires once when its condition starts and again only once the condition has
// clearly ended: hot after the battery cools _hotRearmMargin below the threshold, charged after unplugging. So a battery
// sitting at a threshold never alerts on every read. It starts from the alerts raised before (stored, so an app restart
// while a condition holds does not alert again) and exposes what is raised now for the next start.
final class BatteryAlertTracker {
  BatteryAlertTracker([Set<BatteryAlert> raised = const {}]) : _isChargedRaised = raised.contains(BatteryAlert.charged), _isHotRaised = raised.contains(BatteryAlert.hot);

  // Degrees Celsius.
  static const _hotRearmMargin = 2;

  bool _isChargedRaised;
  bool _isHotRaised;

  Set<BatteryAlert> get raised => {if (_isHotRaised) BatteryAlert.hot, if (_isChargedRaised) BatteryAlert.charged};

  // The alerts this reading raises, in BatteryAlert order; empty when nothing new starts.
  List<BatteryAlert> check(BatteryEntity battery, BatteryAlertPreferencesEntity preferences) => [
    if (_checkHot(battery, preferences)) BatteryAlert.hot,
    if (_checkCharged(battery, preferences)) BatteryAlert.charged,
  ];

  // A switched-off alert forgets it was raised, so switching it on while the condition holds alerts once.
  // Judged on the whole degrees Home shows, so the number on screen and the alert agree.
  bool _checkHot(BatteryEntity battery, BatteryAlertPreferencesEntity preferences) {
    final temperature = battery.temperatureCelsius?.round();
    final threshold = preferences.hotThreshold.celsius;
    final isOverheated = battery.health == BatteryHealth.overheat;
    if (!preferences.isHotAlertOn || !battery.isPresent) return _isHotRaised = false;
    if (isOverheated || (temperature != null && temperature >= threshold)) {
      if (_isHotRaised) return false;
      return _isHotRaised = true;
    }
    // An unknown temperature keeps what was raised: it says nothing about cooling down.
    if (temperature != null && temperature < threshold - _hotRearmMargin) _isHotRaised = false;
    return false;
  }

  bool _checkCharged(BatteryEntity battery, BatteryAlertPreferencesEntity preferences) {
    final level = battery.level;
    if (!preferences.isChargedAlertOn || !battery.isPresent || battery.chargeState == BatteryChargeState.discharging) return _isChargedRaised = false;
    if (battery.chargeState.isPluggedIn && level != null && level >= preferences.chargeLimit.percent) {
      if (_isChargedRaised) return false;
      return _isChargedRaised = true;
    }
    return false;
  }
}
