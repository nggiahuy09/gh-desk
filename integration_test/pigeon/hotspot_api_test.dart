import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/hotspot_api.g.dart';
import 'package:integration_test/integration_test.dart';

// Then the test waits for the accessibility service to be switched on while it runs; see .ai/rules/CONTEXT.md.
const _controlAccess = bool.fromEnvironment('GD_HOTSPOT_ACCESS');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Android switches the service off when the test tool force-stops the app before the run, so it has to come on now:
  // inside a test, Flutter would report the accessibility support it starts as a leak.
  setUpAll(() async {
    if (!_controlAccess || defaultTargetPlatform != TargetPlatform.android) return;
    debugPrint('Switch the GH Deck accessibility service on now');
    while (!await HotspotApi().hasControlAccess()) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    await Future<void>.delayed(const Duration(seconds: 2));
  });

  testWidgets(
    'asking for the state the hotspot is already in needs no access',
    (_) async {
      final isEnabled = await HotspotApi().isEnabled();

      await _switchTo(isEnabled: isEnabled);
      expect(await HotspotApi().isEnabled(), isEnabled);
    },
    skip: defaultTargetPlatform != TargetPlatform.android,
  );

  testWidgets(
    'without the accessibility service a switch is refused with its own code',
    (_) async {
      final isEnabled = await HotspotApi().isEnabled();

      expect(await HotspotApi().hasControlAccess(), isFalse);
      await expectLater(_switchTo(isEnabled: !isEnabled), _throwsCode('accessDenied'));
      expect(await HotspotApi().isEnabled(), isEnabled);
    },
    skip: defaultTargetPlatform != TargetPlatform.android || _controlAccess,
  );

  testWidgets(
    'with the accessibility service the hotspot is switched and switched back, one call at a time',
    (_) async {
      final isEnabled = await HotspotApi().isEnabled();
      expect(await HotspotApi().hasControlAccess(), isTrue);

      final first = _switchTo(isEnabled: !isEnabled);
      await expectLater(_switchTo(isEnabled: isEnabled), _throwsCode('busy'));
      await first;
      expect(await HotspotApi().isEnabled(), !isEnabled);

      await _switchTo(isEnabled: isEnabled);
      expect(await HotspotApi().isEnabled(), isEnabled);
    },
    skip: defaultTargetPlatform != TargetPlatform.android || !_controlAccess,
  );

  // Last, since Android Settings opens over the app; the call only has to reach the Kotlin side and start it.
  testWidgets(
    'the Kotlin side opens the accessibility settings',
    (_) => HotspotApi().openControlAccessSettings(),
    skip: defaultTargetPlatform != TargetPlatform.android,
  );
}

Future<void> _switchTo({required bool isEnabled}) => isEnabled ? HotspotApi().turnOn() : HotspotApi().turnOff();

Matcher _throwsCode(String code) => throwsA(isA<PlatformException>().having((error) => error.code, 'code', code));
