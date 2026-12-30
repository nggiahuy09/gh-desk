import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/kiosk_api.g.dart';
import 'package:integration_test/integration_test.dart';

// Whether GH Deck was made the phone's launcher before the run; see .ai/rules/CONTEXT.md.
const _isDefaultLauncher = bool.fromEnvironment('GD_DEFAULT_LAUNCHER');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'the Kotlin side tells whether GH Deck is the launcher',
    (_) async => expect(await KioskApi().isDefaultLauncher(), _isDefaultLauncher),
    skip: defaultTargetPlatform != TargetPlatform.android,
  );

  // Last, since Android Settings opens over the app; the call only has to reach the Kotlin side and start it.
  testWidgets(
    'the Kotlin side opens the launcher settings',
    (_) => KioskApi().openLauncherSettings(),
    skip: defaultTargetPlatform != TargetPlatform.android,
  );
}
