import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/apps_api.g.dart';
import 'package:integration_test/integration_test.dart';

const _iconSize = 96;
const _settingsPackage = 'com.android.settings';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'the Kotlin side lists the phone apps without GH Deck',
    (_) async {
      final apps = await AppsApi().readApps();

      // More than Settings alone, which Android shows even to an app that may not see the others.
      expect(apps.map((app) => app.packageName).toSet(), allOf(contains(_settingsPackage), hasLength(greaterThan(2)), isNot(contains('com.gh.deck'))));
      expect(apps.map((app) => app.label), everyElement(isNotEmpty));
    },
    skip: defaultTargetPlatform != TargetPlatform.android,
  );

  testWidgets(
    'every listed app has an icon of the asked size',
    (_) async {
      for (final app in await AppsApi().readApps()) {
        final codec = await ui.instantiateImageCodec(await AppsApi().readIcon(app.packageName, app.activityName, _iconSize));
        final image = (await codec.getNextFrame()).image;
        expect((image.width, image.height), (_iconSize, _iconSize), reason: app.packageName);
        image.dispose();
        codec.dispose();
      }
    },
    skip: defaultTargetPlatform != TargetPlatform.android,
  );

  testWidgets(
    'an app that is not there is refused, not ignored',
    (_) async {
      await expectLater(AppsApi().openApp('com.example.missing', 'com.example.missing.Main'), throwsA(isA<PlatformException>()));
      await expectLater(AppsApi().readIcon('com.example.missing', 'com.example.missing.Main', _iconSize), throwsA(isA<PlatformException>()));
    },
    skip: defaultTargetPlatform != TargetPlatform.android,
  );

  // Last, since Android Settings opens over the app; the call only has to reach the Kotlin side and start it.
  testWidgets(
    'the Kotlin side opens an app',
    (_) async {
      final settings = (await AppsApi().readApps()).firstWhere((app) => app.packageName == _settingsPackage);
      await AppsApi().openApp(settings.packageName, settings.activityName);
    },
    skip: defaultTargetPlatform != TargetPlatform.android,
  );
}
