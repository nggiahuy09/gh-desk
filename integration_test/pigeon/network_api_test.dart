import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/network_api.g.dart';
import 'package:integration_test/integration_test.dart';

// Set by the Device tests workflow after it grants usage access with appops; see .github/workflows/device-tests.yml.
const _usageAccess = bool.fromEnvironment('GD_USAGE_ACCESS');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'the Kotlin side reads counters that never go back, each with a later time',
    (_) async {
      final first = await NetworkApi().readCounters();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final second = await NetworkApi().readCounters();

      expect(second.elapsedMillis - first.elapsedMillis, greaterThanOrEqualTo(50));
      expect(first.totalRxBytes, isNotNull);
      expect(first.totalTxBytes, isNotNull);
      expect(second.totalRxBytes, greaterThanOrEqualTo(first.totalRxBytes!));
      expect(second.totalTxBytes, greaterThanOrEqualTo(first.totalTxBytes!));
      expect(first.mobileRxBytes, anyOf(isNull, greaterThanOrEqualTo(0)));
      expect(first.mobileTxBytes, anyOf(isNull, greaterThanOrEqualTo(0)));
    },
    skip: defaultTargetPlatform != TargetPlatform.android,
  );

  testWidgets(
    'without usage access the mobile data is refused with its own code',
    (_) async {
      final (:from, :to) = _today();

      expect(await NetworkApi().hasUsageAccess(), isFalse);
      await expectLater(NetworkApi().readMobileUsage(from, to), throwsA(isA<PlatformException>().having((error) => error.code, 'code', 'usageAccessDenied')));
    },
    skip: defaultTargetPlatform != TargetPlatform.android || _usageAccess,
  );

  testWidgets(
    'with usage access the mobile data of the month holds that of the day',
    (_) async {
      final now = DateTime.now();
      final (:from, :to) = _today();

      expect(await NetworkApi().hasUsageAccess(), isTrue);
      final today = await NetworkApi().readMobileUsage(from, to);
      final thisMonth = await NetworkApi().readMobileUsage(
        DateTime(now.year, now.month).millisecondsSinceEpoch,
        DateTime(now.year, now.month + 1).millisecondsSinceEpoch,
      );

      expect(today.rxBytes, greaterThanOrEqualTo(0));
      expect(today.txBytes, greaterThanOrEqualTo(0));
      expect(thisMonth.rxBytes, greaterThanOrEqualTo(today.rxBytes));
      expect(thisMonth.txBytes, greaterThanOrEqualTo(today.txBytes));
    },
    skip: defaultTargetPlatform != TargetPlatform.android || !_usageAccess,
  );

  // Last, since Android Settings opens over the app; the call only has to reach the Kotlin side and start it.
  testWidgets(
    'the Kotlin side opens the usage access settings',
    (_) => NetworkApi().openUsageAccessSettings(),
    skip: defaultTargetPlatform != TargetPlatform.android,
  );
}

// Milliseconds since the epoch of local midnight and the next one.
({int from, int to}) _today() {
  final now = DateTime.now();
  return (from: DateTime(now.year, now.month, now.day).millisecondsSinceEpoch, to: DateTime(now.year, now.month, now.day + 1).millisecondsSinceEpoch);
}
