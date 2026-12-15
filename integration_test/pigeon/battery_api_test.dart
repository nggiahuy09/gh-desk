import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/battery_api.g.dart';
import 'package:integration_test/integration_test.dart';

// Set by the Device tests workflow after it fakes the emulator battery; see .github/workflows/device-tests.yml.
const _batteryFixture = bool.fromEnvironment('GD_BATTERY_FIXTURE');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'the Kotlin side reads a battery snapshot in range',
    (_) async {
      final snapshot = await BatteryApi().read();

      expect(snapshot.isPresent, isTrue);
      expect(snapshot.level, isNotNull);
      expect(snapshot.level, inInclusiveRange(0, 100));
      expect(snapshot.temperatureCelsius, anyOf(isNull, inInclusiveRange(-40.0, 100.0)));
      expect(snapshot.chargeTimeRemainingMillis, anyOf(isNull, greaterThanOrEqualTo(0)));
    },
    skip: defaultTargetPlatform != TargetPlatform.android,
  );

  testWidgets(
    'the Kotlin side maps the battery values faked on the emulator',
    (_) async {
      final snapshot = await BatteryApi().read();

      expect(snapshot.health, PlatformBatteryHealth.overheat);
      expect(snapshot.plug, PlatformBatteryPlug.usb);
      expect(snapshot.status, PlatformBatteryStatus.notCharging);
      expect(snapshot.temperatureCelsius, 41.5);
      expect(snapshot.level, 42);
      expect(snapshot.isPresent, isTrue);
    },
    skip: defaultTargetPlatform != TargetPlatform.android || !_batteryFixture,
  );
}
