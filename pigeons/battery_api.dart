import 'package:pigeon/pigeon.dart';

// Reads the phone's battery from Android's sticky ACTION_BATTERY_CHANGED broadcast; the caller polls it.
@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/base/gateway/platform/pigeon/battery_api.g.dart',
    dartPackageName: 'gh_deck',
    kotlinOut: 'android/app/src/main/kotlin/com/gh/deck/pigeon/BatteryApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.gh.deck.pigeon', errorClassName: 'BatteryApiError', fileSpecificClassNameComponent: 'BatteryApi'),
  ),
)
class PlatformBatterySnapshot {
  PlatformBatterySnapshot({
    required this.health,
    required this.plug,
    required this.status,
    required this.temperatureCelsius,
    required this.chargeTimeRemainingMillis,
    required this.level,
    required this.isPresent,
  });

  PlatformBatteryHealth health;
  PlatformBatteryPlug plug;
  PlatformBatteryStatus status;

  // Null when the battery does not report it.
  double? temperatureCelsius;

  // Android's own estimate until full (BatteryManager.computeChargeTimeRemaining, Android 9+), asked only while charging; null otherwise or when it has none.
  int? chargeTimeRemainingMillis;

  // Percent 0–100, rounded down like the system status bar; null when the battery does not report it.
  int? level;

  // False on a device with no battery (TV box, some emulators): the other values are then meaningless.
  bool isPresent;
}

@HostApi()
abstract class BatteryApi {
  PlatformBatterySnapshot read();
}

enum PlatformBatteryHealth { good, overheat, dead, overVoltage, failure, cold, unknown }

// other is plugged into a source Android has no constant for (e.g. an OEM fast charger); unknown is not reported.
enum PlatformBatteryPlug { none, ac, usb, wireless, dock, other, unknown }

// Android's BATTERY_STATUS_*: notCharging is plugged in but held (for example by an 80% charge limit).
enum PlatformBatteryStatus { charging, discharging, full, notCharging, unknown }
