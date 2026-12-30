import 'package:pigeon/pigeon.dart';

// GH Deck as the phone's launcher (its home app), so the Home button always comes back to it. Only the user can choose the launcher.
@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/base/gateway/platform/pigeon/kiosk_api.g.dart',
    dartPackageName: 'gh_deck',
    kotlinOut: 'android/app/src/main/kotlin/com/gh/deck/pigeon/KioskApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.gh.deck.pigeon', errorClassName: 'KioskApiError', fileSpecificClassNameComponent: 'KioskApi'),
  ),
)
@HostApi()
abstract class KioskApi {
  // False too while no launcher is chosen, when Android asks at every press of Home.
  bool isDefaultLauncher();

  // Android's page for choosing the launcher, to choose GH Deck or to go back to another one; the main Settings page on ROMs without it.
  void openLauncherSettings();
}
