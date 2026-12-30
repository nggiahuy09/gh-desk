import 'package:pigeon/pigeon.dart';

// The phone's Wi-Fi hotspot. Android lets no normal app switch it, so an accessibility service the user allows opens its Settings page and taps the switch.
@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/base/gateway/platform/pigeon/hotspot_api.g.dart',
    dartPackageName: 'gh_deck',
    kotlinOut: 'android/app/src/main/kotlin/com/gh/deck/pigeon/HotspotApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.gh.deck.pigeon', errorClassName: 'HotspotApiError', fileSpecificClassNameComponent: 'HotspotApi'),
  ),
)
@HostApi()
abstract class HotspotApi {
  // Needs no permission from the user. Throws 'stateUnknown' when Android does not answer.
  @async
  bool isEnabled();

  // Whether the user has switched on the app's accessibility service, which only system Settings can do.
  bool hasControlAccess();

  void openControlAccessSettings();

  // Both show the hotspot page while they work, then come back to the app; they return once the hotspot is on or off, at once when it already is.
  // They throw 'accessDenied' without the accessibility service, 'phoneLocked', 'busy' while an earlier call still runs,
  // 'serviceNotRunning' when that service is on but Android has not started it in time, 'unavailable' when the phone has no hotspot page,
  // 'pageTimeout' when no switch showed on that page in time, 'switchLocked' when Settings has disabled the switch (as Android 16 and older do with Data Saver on),
  // 'stateUnknown' like isEnabled(), and 'notChanged' when the hotspot stayed as it was; a tap that changed nothing is then undone.
  @async
  void turnOn();

  @async
  void turnOff();
}
