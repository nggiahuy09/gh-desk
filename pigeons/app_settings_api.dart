import 'package:pigeon/pigeon.dart';

// Opens the app's pages in Android Settings, for permissions only Settings can grant again.
@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/base/gateway/platform/pigeon/app_settings_api.g.dart',
    dartPackageName: 'gh_deck',
    kotlinOut: 'android/app/src/main/kotlin/com/gh/deck/pigeon/AppSettingsApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.gh.deck.pigeon', errorClassName: 'AppSettingsApiError', fileSpecificClassNameComponent: 'AppSettingsApi'),
  ),
)
@HostApi()
abstract class AppSettingsApi {
  // The app's notification settings (Android 8+), or its App info page on older versions or ROMs without that screen.
  void openNotificationSettings();
}
