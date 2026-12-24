import 'package:pigeon/pigeon.dart';

// The phone's network traffic: Android's byte counters, which the caller polls to get a speed, and the mobile data it has recorded.
@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/base/gateway/platform/pigeon/network_api.g.dart',
    dartPackageName: 'gh_deck',
    kotlinOut: 'android/app/src/main/kotlin/com/gh/deck/pigeon/NetworkApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.gh.deck.pigeon', errorClassName: 'NetworkApiError', fileSpecificClassNameComponent: 'NetworkApi'),
  ),
)
class PlatformTrafficCounters {
  PlatformTrafficCounters({required this.interfaces, required this.elapsedMillis});

  // One entry per connected network. VPN tunnels are left out: their traffic is counted again on the network below them.
  List<PlatformInterfaceCounters> interfaces;

  // When they were asked for, on the clock that runs since boot, so a changed system time never bends a speed.
  // The bytes can be up to 1 s older (Android caches them), so read them 2 s apart or more.
  int elapsedMillis;
}

// Compare only entries with the same name: a network that comes or goes takes its bytes since boot with it.
class PlatformInterfaceCounters {
  PlatformInterfaceCounters({required this.name, required this.rxBytes, required this.txBytes, required this.isMobile});

  String name;
  int rxBytes;
  int txBytes;
  bool isMobile;
}

class PlatformDataUsage {
  PlatformDataUsage({required this.rxBytes, required this.txBytes});

  int rxBytes;
  int txBytes;
}

@HostApi()
abstract class NetworkApi {
  PlatformTrafficCounters readCounters();

  // Whether the user has allowed usage access, which only system Settings can grant.
  bool hasUsageAccess();

  // The app's own usage access screen, or the list of apps on versions without one.
  void openUsageAccessSettings();

  // Mobile data of every SIM from the start up to the end, as system Settings counts it. Without usage access it throws 'usageAccessDenied'.
  // For a range still running, pass its end in the future (the next midnight), not now: Android keeps hourly totals and counts only
  // part of the current hour when the range ends inside it. Before Android 9 it throws 'unavailable'.
  @TaskQueue(type: TaskQueueType.serialBackgroundThread)
  PlatformDataUsage readMobileUsage(int fromMillis, int toMillis);
}
