import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/app_settings_api.g.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Android Settings opens over the app; the call only has to reach the Kotlin side and start it.
  testWidgets(
    'the Kotlin side opens the app notification settings',
    (_) => AppSettingsApi().openNotificationSettings(),
    skip: defaultTargetPlatform != TargetPlatform.android,
  );
}
