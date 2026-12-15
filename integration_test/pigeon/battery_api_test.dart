import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/battery_api.g.dart';
import 'package:integration_test/integration_test.dart';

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
    },
    skip: defaultTargetPlatform != TargetPlatform.android,
  );
}
