import 'package:pigeon/pigeon.dart';

// Smoke-test API proving the Dart ↔ Kotlin channel works; the host answers "pong".
@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/base/gateway/platform/pigeon/ping_api.g.dart',
    dartPackageName: 'gh_deck',
    kotlinOut: 'android/app/src/main/kotlin/com/gh/deck/pigeon/PingApi.g.kt',
    // Per-file names, so several generated files can share the com.gh.deck.pigeon package.
    kotlinOptions: KotlinOptions(package: 'com.gh.deck.pigeon', errorClassName: 'PingApiError', fileSpecificClassNameComponent: 'PingApi'),
  ),
)
@HostApi()
abstract class PingApi {
  String ping();
}
