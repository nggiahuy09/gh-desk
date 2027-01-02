import 'package:pigeon/pigeon.dart';

// The apps the phone's launcher lists, so the user can open another app from GH Deck.
@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/base/gateway/platform/pigeon/apps_api.g.dart',
    dartPackageName: 'gh_deck',
    kotlinOut: 'android/app/src/main/kotlin/com/gh/deck/pigeon/AppsApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.gh.deck.pigeon', errorClassName: 'AppsApiError', fileSpecificClassNameComponent: 'AppsApi'),
  ),
)
// One launcher icon: an app with two of them is listed twice, with the same package and another activity.
class PlatformApp {
  PlatformApp({required this.activityName, required this.label, required this.packageName});

  String activityName;
  String label;
  String packageName;
}

@HostApi()
abstract class AppsApi {
  // In the phone language and its alphabetical order, without GH Deck itself.
  @TaskQueue(type: TaskQueueType.serialBackgroundThread)
  List<PlatformApp> readApps();

  // The icon as the phone draws it, as a square PNG.
  @TaskQueue(type: TaskQueueType.serialBackgroundThread)
  Uint8List readIcon(String packageName, String activityName, int sizePx);

  // Throws when the app is gone or switched off.
  void openApp(String packageName, String activityName);
}
