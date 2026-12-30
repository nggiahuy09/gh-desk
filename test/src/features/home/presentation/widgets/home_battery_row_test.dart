import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/define/theme/gd_colors.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_charge_state_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_health_enum.dart';
import 'package:gh_deck/src/features/shell/presentation/views/shell_view.dart';

import '../../../../../helpers/app_fonts.dart';
import '../../../../../helpers/fake_battery_repo.dart';
import '../../../../../helpers/fake_clock_repo.dart';
import '../../../../../helpers/fake_feature_registry.dart';
import '../../../../../helpers/fake_hotspot_repo.dart';
import '../../../../../helpers/fake_locale_repo.dart';
import '../../../../../helpers/fake_network_repo.dart';
import '../../../../../helpers/fake_reminder_repo.dart';
import '../../../../../helpers/fake_water_repo.dart';
import '../../../../../helpers/fake_weather_repo.dart';
import '../../../../../helpers/test_screen.dart';

// Full on the charger: the level turns ok.
const _full = BatteryEntity(chargeState: BatteryChargeState.full, health: BatteryHealth.good, fullAt: null, temperatureCelsius: 33.2, level: 100, isPresent: true);
// On battery, getting low and warm.
const _low = BatteryEntity(chargeState: BatteryChargeState.discharging, health: BatteryHealth.good, fullAt: null, temperatureCelsius: 41.4, level: 25, isPresent: true);
// On battery, nearly empty and overheated.
const _critical = BatteryEntity(
  chargeState: BatteryChargeState.discharging,
  health: BatteryHealth.overheat,
  fullAt: null,
  temperatureCelsius: 39.0,
  level: 12,
  isPresent: true,
);

// Goldens are compared on Linux only (CI); WIDGET_GUIDE says how to re-record them.
void main() {
  setUp(() {
    registerLocaleRepository(FakeLocaleRepository());
    registerFeatureRegistry(const [], FakeFeatureRegistryRepository());
    registerClockRepository();
    registerHotspotRepository();
    registerNetworkRepository();
    registerReminderRepository();
    registerWaterRepository();
    registerWeatherRepositories();
  });

  testWidgets('the design battery shows its level, charging caption and full time, uncoloured', (tester) async {
    registerBatteryRepository();
    await _pumpHome(tester);

    expect(find.text('62%'), findsOneWidget);
    expect(find.text('Charging · 31°C'), findsOneWidget);
    expect(find.text('Full ~11:05'), findsOneWidget);
    expect(_colorOf(tester, '62%'), GDColors.lock.text);
    expect(_colorOf(tester, 'Charging · 31°C'), GDColors.lock.textSecondary);
  });

  testWidgets('full on the charger shows the level in the ok colour', (tester) async {
    registerBatteryRepository(FakeBatteryRepository(const Right(_full)));
    await _pumpHome(tester);

    expect(find.text('Full · 33°C'), findsOneWidget);
    expect(find.textContaining('Full ~'), findsNothing);
    expect(_colorOf(tester, '100%'), GDColors.lock.ok);
    expect(_colorOf(tester, 'Full · 33°C'), GDColors.lock.textSecondary);
    await expectLater(find.byType(ShellView), matchesGoldenFile('goldens/home_battery_ok.png'));
  });

  testWidgets('low on battery and warm shows the level and caption in the warn colour', (tester) async {
    registerBatteryRepository(FakeBatteryRepository(const Right(_low)));
    await _pumpHome(tester);

    expect(_colorOf(tester, '25%'), GDColors.lock.warn);
    expect(_colorOf(tester, 'On battery · 41°C'), GDColors.lock.warn);
    await expectLater(find.byType(ShellView), matchesGoldenFile('goldens/home_battery_warn.png'));
  });

  testWidgets('nearly empty and overheated shows the level and caption in the error colour', (tester) async {
    registerBatteryRepository(FakeBatteryRepository(const Right(_critical)));
    await _pumpHome(tester);

    expect(_colorOf(tester, '12%'), GDColors.lock.error);
    expect(_colorOf(tester, 'On battery · 39°C'), GDColors.lock.error);
    await expectLater(find.byType(ShellView), matchesGoldenFile('goldens/home_battery_error.png'));
  });

  group('the level colour', () {
    for (final (chargeState, level, expected) in [
      (BatteryChargeState.discharging, 31, GDColors.lock.text),
      (BatteryChargeState.discharging, 30, GDColors.lock.warn),
      (BatteryChargeState.discharging, 16, GDColors.lock.warn),
      (BatteryChargeState.discharging, 15, GDColors.lock.error),
      // Plugged in, a low level is on its way up or held on purpose.
      (BatteryChargeState.charging, 10, GDColors.lock.text),
      (BatteryChargeState.notCharging, 10, GDColors.lock.text),
    ]) {
      testWidgets('is $expected at $level% while ${chargeState.name}', (tester) async {
        registerBatteryRepository(FakeBatteryRepository(Right(_battery(chargeState: chargeState, level: level))));
        await _pumpHome(tester);

        expect(_colorOf(tester, '$level%'), expected);
      });
    }
  });

  group('the caption colour', () {
    for (final (temperature, expected) in [(39.4, GDColors.lock.textSecondary), (39.5, GDColors.lock.warn), (44.0, GDColors.lock.warn), (45.0, GDColors.lock.error)]) {
      testWidgets('is $expected at $temperature °C', (tester) async {
        registerBatteryRepository(FakeBatteryRepository(Right(_battery(temperatureCelsius: temperature))));
        await _pumpHome(tester);

        expect(_colorOf(tester, find.textContaining('On battery')), expected);
      });
    }
  });

  testWidgets('plugged in but held says not charging; no temperature leaves it out', (tester) async {
    registerBatteryRepository(FakeBatteryRepository(Right(_battery(chargeState: BatteryChargeState.notCharging, temperatureCelsius: null))));
    await _pumpHome(tester);

    expect(find.text('Not charging'), findsOneWidget);
  });

  testWidgets('charging with no estimate yet leaves the full time out', (tester) async {
    registerBatteryRepository(FakeBatteryRepository(Right(_battery(chargeState: BatteryChargeState.charging))));
    await _pumpHome(tester);

    expect(find.text('Charging · 31°C'), findsOneWidget);
    expect(find.textContaining('Full ~'), findsNothing);
  });

  testWidgets('loading shows a placeholder until the first reading arrives, then the reading', (tester) async {
    final repository = FakeBatteryRepository.pending();
    registerBatteryRepository(repository);
    await _pumpHome(tester);

    expect(find.text('--%'), findsOneWidget);
    expect(find.text('Reading the battery…'), findsOneWidget);

    repository.send(Right(designBattery));
    await tester.pumpAndSettle();
    expect(find.text('62%'), findsOneWidget);
  });

  testWidgets('a failed read says the battery is unavailable', (tester) async {
    registerBatteryRepository(FakeBatteryRepository(Left(GDUnknownException(StateError('channel-error'), StackTrace.empty))));
    await _pumpHome(tester);

    expect(find.text('--%'), findsOneWidget);
    expect(find.text('Battery unavailable'), findsOneWidget);
  });

  testWidgets('a device with no battery says so', (tester) async {
    registerBatteryRepository(FakeBatteryRepository(Right(_battery(isPresent: false))));
    await _pumpHome(tester);

    expect(find.text('--%'), findsOneWidget);
    expect(find.text('No battery'), findsOneWidget);
  });

  testWidgets('shows in Vietnamese', (tester) async {
    registerBatteryRepository(FakeBatteryRepository(const Right(_full)));
    tester.platformDispatcher.localesTestValue = [const Locale('vi')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await _pumpHome(tester);

    expect(find.text('Đã đầy · 33°C'), findsOneWidget);
  });
}

BatteryEntity _battery({
  BatteryChargeState chargeState = BatteryChargeState.discharging,
  double? temperatureCelsius = 31.0,
  int level = 62,
  bool isPresent = true,
}) => BatteryEntity(chargeState: chargeState, health: BatteryHealth.good, fullAt: null, temperatureCelsius: temperatureCelsius, level: level, isPresent: isPresent);

// The colour of the Text found by its exact string, or by a finder.
Color? _colorOf(WidgetTester tester, Object textOrFinder) {
  final finder = textOrFinder is Finder ? textOrFinder : find.text('$textOrFinder');
  return tester.widget<Text>(finder).style?.color;
}

Future<void> _pumpHome(WidgetTester tester) async {
  setTestScreen(tester, TestScreen.design);
  await loadAppFonts(tester);
  await tester.pumpWidget(const GHDeckApp());
  await tester.pumpAndSettle();
}
