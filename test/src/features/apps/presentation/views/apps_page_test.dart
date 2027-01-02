import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/routes/router.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/apps/presentation/views/apps_page.dart';
import 'package:gh_deck/src/features/home/presentation/views/home_page.dart';

import '../../../../../helpers/app_fonts.dart';
import '../../../../../helpers/fake_apps_repo.dart';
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

final _failure = GDUnknownException(StateError('refused'), StackTrace.empty);

// More than fit on any test screen.
final List<String> _manyLabels = [for (var index = 100; index < 220; index++) 'App$index'];

void main() {
  late FakeAppsRepository apps;

  setUp(() {
    apps = FakeAppsRepository(['Clock', 'Mail']);
    registerAppsRepository(apps);
    registerLocaleRepository(FakeLocaleRepository());
    registerFeatureRegistry(const [], FakeFeatureRegistryRepository());
    registerClockRepository();
    registerHotspotRepository();
    registerNetworkRepository();
    registerReminderRepository();
    registerWaterRepository();
    registerWeatherRepositories();
    registerBatteryRepository();
  });

  testWidgets('opens from Home, lists the apps with their icons, and a tap opens one', (tester) async {
    await _pump(tester, location: GDRoutes.home);
    await tester.tap(find.text('Apps'));
    await tester.pumpAndSettle();

    expect(find.byType(AppsPage), findsOneWidget);
    expect(find.text('2 apps'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));
    expect(tester.getSemantics(find.text('Mail')), containsSemantics(hasTapAction: true, isButton: true, label: 'Mail'));

    await tester.tap(find.text('Mail'));
    await tester.pumpAndSettle();
    expect(apps.opened, ['Mail']);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(AppsPage), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('the Home button of the phone closes it, also with Settings open', (tester) async {
    await _pump(tester, location: GDRoutes.home);

    for (final action in ['Apps', 'Settings']) {
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsNothing);

      // What MainActivity.kt sends when Home is pressed.
      await tester.binding.handlePushRoute('/');
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget, reason: action);
    }

    await tester.binding.handlePushRoute('/');
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('shows five apps a row on the design screen, as on the canvas', (tester) async {
    apps.apps = [for (final label in _manyLabels) installedApp(label)];
    await _pump(tester);
    final firstTop = tester.getTopLeft(find.text('App100')).dy;

    expect(tester.getTopLeft(find.text('App104')).dy, firstTop);
    expect(tester.getTopLeft(find.text('App105')).dy, greaterThan(firstTop));
  });

  testWidgets('asks only for the icons in view', (tester) async {
    apps.apps = [for (final label in _manyLabels) installedApp(label)];
    await _pump(tester);
    expect(apps.iconRequests, contains('App100'));
    expect(apps.iconRequests, isNot(contains('App219')));

    await tester.scrollUntilVisible(find.text('App219'), 400.0);
    await tester.pumpAndSettle();
    expect(apps.iconRequests, contains('App219'));
    expect(apps.iconRequests.toSet(), hasLength(apps.iconRequests.length));
  });

  testWidgets('an app installed while the app was hidden shows on the way back', (tester) async {
    await _pump(tester);
    apps.apps = [...apps.apps, installedApp('Notes')];

    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('3 apps'), findsOneWidget);
  });

  testWidgets('an app that is gone says so and leaves the list', (tester) async {
    await _pump(tester);
    apps
      ..openFailure = _failure
      ..apps = [installedApp('Mail')];

    await tester.tap(find.text('Clock'));
    await tester.pumpAndSettle();
    expect(find.text("Can't open Clock. It may have been removed."), findsOneWidget);
    expect(find.text('Clock'), findsNothing);
  });

  testWidgets('a list that cannot be read offers to try again', (tester) async {
    apps.listFailure = _failure;
    await _pump(tester);
    expect(find.text("Can't read the apps on this phone."), findsOneWidget);

    apps.listFailure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Clock'), findsOneWidget);
  });

  testWidgets('a phone with no other app says so', (tester) async {
    apps.apps = [];
    await _pump(tester);

    expect(find.text('No other apps on this phone.'), findsOneWidget);
  });

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      for (final textScale in [1.0, 1.5]) {
        testWidgets('lays out without overflow on ${screen.name} in ${locale.languageCode} at text size $textScale', (tester) async {
          apps.apps = [installedApp('Google Authenticator for work'), for (final label in _manyLabels) installedApp(label)];
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await _pump(tester, locale: locale, screen: screen);

          expect(tester.takeException(), isNull);
          expect(find.text(locale.languageCode == 'vi' ? '121 ứng dụng' : '121 apps'), findsOneWidget);
          // The label stays on one line, so every row is as high as the first.
          expect(tester.getSize(find.text('Google Authenticator for work')).height, tester.getSize(find.text('App100')).height);
        });
      }
    }
  }
}

Future<void> _pump(WidgetTester tester, {Locale locale = const Locale('en'), TestScreen screen = TestScreen.design, String location = GDRoutes.apps}) async {
  setTestScreen(tester, screen);
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await loadAppFonts(tester);
  await tester.pumpWidget(GHDeckApp(initialLocation: location));
  await tester.pumpAndSettle();
}
