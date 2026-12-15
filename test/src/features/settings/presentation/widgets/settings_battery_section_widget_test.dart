import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/routes/router.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alert_preferences_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alerts_module.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_charge_limit_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_hot_threshold_enum.dart';
import 'package:gh_deck/src/features/battery/domain/repositories/battery_alert_repo.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_kind_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/repositories/permission_repo.dart';

import '../../../../../helpers/app_fonts.dart';
import '../../../../../helpers/fake_battery_repo.dart';
import '../../../../../helpers/fake_clock_repo.dart';
import '../../../../../helpers/fake_feature_registry.dart';
import '../../../../../helpers/fake_locale_repo.dart';
import '../../../../../helpers/fake_permission_repo.dart';
import '../../../../../helpers/fake_weather_repo.dart';
import '../../../../../helpers/test_screen.dart';

void main() {
  late FakeBatteryAlertRepository alerts;
  late FakeFeatureRegistryRepository modules;

  setUp(() {
    alerts = FakeBatteryAlertRepository();
    modules = FakeFeatureRegistryRepository();
    registerLocaleRepository(FakeLocaleRepository());
    registerFeatureRegistry(const [batteryAlertsModule], modules, FakePermissionRepository({PermissionKind.postNotifications: PermissionStatus.granted}));
    registerClockRepository();
    registerWeatherRepositories();
    registerBatteryRepository(FakeBatteryRepository(), alerts);
  });

  testWidgets('shows both alerts on with their default thresholds, and says to turn the module on', (tester) async {
    await _openBattery(tester);

    expect(find.text('Hot battery'), findsOneWidget);
    expect(find.text('Charged'), findsOneWidget);
    for (final option in ['38°C', '40°C', '42°C', '45°C', '80%', '90%', '100%']) {
      expect(find.text(option), findsOneWidget, reason: option);
    }
    expect(tester.widgetList<Switch>(find.byType(Switch)).map((toggle) => toggle.value), [isTrue, isTrue]);
    expect(find.text("Battery alerts aren't running. Turn them on in Modules and allow notifications."), findsOneWidget);
  });

  testWidgets('with the module on, the hint is gone', (tester) async {
    await modules.setEnabled(batteryAlertsModule.id, isEnabled: true);
    await _openBattery(tester);

    expect(find.textContaining("aren't running"), findsNothing);
  });

  testWidgets('switched on but without the notification permission, the hint still shows', (tester) async {
    await getIt.unregister<PermissionRepository>();
    getIt.registerSingleton<PermissionRepository>(FakePermissionRepository({PermissionKind.postNotifications: PermissionStatus.denied}));
    await modules.setEnabled(batteryAlertsModule.id, isEnabled: true);
    await _openBattery(tester);

    expect(find.textContaining("aren't running"), findsOneWidget);
  });

  testWidgets('picking a threshold or a switch saves every choice together', (tester) async {
    await _openBattery(tester);

    await tester.tap(find.text('42°C'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('80%'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();

    expect(alerts.saved, const [
      BatteryAlertPreferencesEntity(hotThreshold: BatteryHotThreshold.celsius42),
      BatteryAlertPreferencesEntity(chargeLimit: BatteryChargeLimit.percent80, hotThreshold: BatteryHotThreshold.celsius42),
      BatteryAlertPreferencesEntity(chargeLimit: BatteryChargeLimit.percent80, hotThreshold: BatteryHotThreshold.celsius42, isChargedAlertOn: false),
    ]);
    expect(tester.widgetList<Switch>(find.byType(Switch)).map((toggle) => toggle.value), [isTrue, isFalse]);
  });

  testWidgets('a failed save says so briefly', (tester) async {
    await getIt.unregister<BatteryAlertRepository>();
    getIt.registerSingleton<BatteryAlertRepository>(FakeBatteryAlertRepository(saveAnswer: Left(GDUnknownException(StateError('disk full'), StackTrace.empty))));
    await _openBattery(tester);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    expect(find.text("Couldn't save the battery settings. Please try again."), findsOneWidget);
    expect(tester.widgetList<Switch>(find.byType(Switch)).map((toggle) => toggle.value), [isTrue, isTrue]);
  });

  testWidgets('shows in Vietnamese', (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('vi')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await _openBattery(tester);

    expect(find.text('Pin nóng'), findsOneWidget);
    expect(find.text('Báo từ'), findsOneWidget);
  });

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      testWidgets('lays out without overflow on ${screen.name} in ${locale.languageCode}', (tester) async {
        setTestScreen(tester, screen);
        tester.platformDispatcher.localesTestValue = [locale];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await loadAppFonts(tester);

        await _openBattery(tester);

        expect(tester.takeException(), isNull);
      });
    }
  }
}

Future<void> _openBattery(WidgetTester tester) async {
  await tester.pumpWidget(const GHDeckApp(initialLocation: GDRoutes.settings));
  await tester.pumpAndSettle();
  await tester.tap(find.byWidgetPredicate((widget) => widget is Text && (widget.data == 'Battery' || widget.data == 'Pin')).first);
  await tester.pumpAndSettle();
}
