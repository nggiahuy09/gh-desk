import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/routes/router.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/home/presentation/views/home_page.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_kind_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';
import 'package:gh_deck/src/shared/permissions/presentation/views/permission_guide_page.dart';

import '../../../../../helpers/fake_battery_repo.dart';
import '../../../../../helpers/fake_clock_repo.dart';
import '../../../../../helpers/fake_feature_registry.dart';
import '../../../../../helpers/fake_hotspot_repo.dart';
import '../../../../../helpers/fake_locale_repo.dart';
import '../../../../../helpers/fake_network_repo.dart';
import '../../../../../helpers/fake_permission_repo.dart';
import '../../../../../helpers/fake_reminder_repo.dart';
import '../../../../../helpers/fake_water_repo.dart';
import '../../../../../helpers/fake_weather_repo.dart';
import '../../../../../helpers/test_screen.dart';

const PermissionKind _notificationAccess = PermissionKind.notificationAccess;
const PermissionKind _location = PermissionKind.location;

void main() {
  setUp(() {
    registerLocaleRepository(FakeLocaleRepository());
    // Leaving the guide lands on the shell, which reads the modules and shows the clock.
    registerFeatureModules(const [], FakeFeatureRegistryRepository());
    registerClockRepository();
    registerHotspotRepository();
    registerNetworkRepository();
    registerReminderRepository();
    registerWaterRepository();
    registerWeatherRepositories();
    registerBatteryRepository();
  });

  testWidgets('a special access lists the restricted-settings step and opens system Settings', (tester) async {
    final permissions = FakePermissionRepository({_notificationAccess: PermissionStatus.blocked});
    await _pumpGuide(tester, permissions, _notificationAccess);

    expect(find.text('Let GH Deck read notifications'), findsOneWidget);
    expect(find.text('Allow restricted settings'), findsOneWidget);
    expect(find.text('Turn on Notification access'), findsOneWidget);
    expect(find.text('Come back here'), findsOneWidget);
    expect(find.text('Not granted yet, so this stays off.'), findsOneWidget);

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();

    expect(permissions.openedSettings, [_notificationAccess]);
  });

  testWidgets('a pop-up permission offers Allow and no restricted-settings step', (tester) async {
    final permissions = FakePermissionRepository({_location: PermissionStatus.denied})..answerRequest(_location, PermissionStatus.blocked);
    await _pumpGuide(tester, permissions, _location);

    expect(find.text('Allow restricted settings'), findsNothing);
    expect(find.text('Tap Allow in the pop-up.'), findsOneWidget);

    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();

    expect(permissions.requests, [_location]);
    expect(find.text('Open settings'), findsOneWidget);
  });

  testWidgets('a permission the device cannot grant shows why and no steps', (tester) async {
    await _pumpGuide(tester, FakePermissionRepository.none(), _location);

    expect(find.text("This device can't grant it, so this stays off."), findsOneWidget);
    expect(find.text('Turn on Location'), findsNothing);
  });

  testWidgets('a grant closes the guide; opened directly it goes Home', (tester) async {
    final permissions = FakePermissionRepository({_location: PermissionStatus.blocked});
    await _pumpGuide(tester, permissions, _location);

    permissions.setStatus(_location, PermissionStatus.granted);
    await tester.pumpAndSettle();

    expect(find.byType(PermissionGuidePage), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('Not now leaves without granting', (tester) async {
    await _pumpGuide(tester, FakePermissionRepository({_location: PermissionStatus.denied}), _location);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('a failed check shows the error instead of the steps', (tester) async {
    await _pumpGuide(tester, FakePermissionRepository(const {}, failure: GDUnknownException(StateError('platform'), StackTrace.empty)), _location);

    expect(find.text("Couldn't check the permission. Please try again."), findsOneWidget);
    expect(find.text('Turn on Location'), findsNothing);
  });

  testWidgets('an unknown permission in the route goes Home', (tester) async {
    registerPermissionRepository(FakePermissionRepository.none());

    await tester.pumpWidget(const GHDeckApp(initialLocation: '/permission/camera'));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('shows in Vietnamese', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('vi')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await _pumpGuide(tester, FakePermissionRepository({_notificationAccess: PermissionStatus.blocked}), _notificationAccess);

    expect(find.text('Cho GH Deck đọc thông báo'), findsOneWidget);
    expect(find.text('Bật Truy cập thông báo'), findsOneWidget);
  });

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      testWidgets('lays out without overflow on ${screen.name} in ${locale.languageCode}', (tester) async {
        setTestScreen(tester, screen);
        tester.platformDispatcher.localesTestValue = [locale];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);

        await _pumpGuide(tester, FakePermissionRepository({_notificationAccess: PermissionStatus.blocked}), _notificationAccess);

        expect(tester.takeException(), isNull);
        expect(find.byType(FilledButton), findsNWidgets(2));
      });
    }
  }
}

Future<void> _pumpGuide(WidgetTester tester, FakePermissionRepository permissions, PermissionKind permission) async {
  registerPermissionRepository(permissions);
  await tester.pumpWidget(GHDeckApp(initialLocation: GDRoutes.permissionGuideOf(permission)));
  await tester.pumpAndSettle();
}
