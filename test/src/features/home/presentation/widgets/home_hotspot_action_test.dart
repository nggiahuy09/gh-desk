import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/define/theme/gd_theme.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/home/presentation/widgets/home_hotspot_action_widget.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_kind_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';
import 'package:gh_deck/src/shared/permissions/presentation/views/permission_guide_page.dart';

import '../../../../../helpers/app_fonts.dart';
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

const PermissionKind _control = PermissionKind.hotspotControl;
final _error = StateError('refused');

void main() {
  late FakeHotspotRepository hotspot;
  late FakePermissionRepository permissions;

  setUp(() {
    hotspot = FakeHotspotRepository();
    permissions = FakePermissionRepository({_control: PermissionStatus.blocked});
    registerLocaleRepository(FakeLocaleRepository());
    registerFeatureModules(const [], FakeFeatureRegistryRepository());
    registerPermissionRepository(permissions);
    registerClockRepository();
    registerHotspotRepository(hotspot);
    registerNetworkRepository();
    registerReminderRepository();
    registerWaterRepository();
    registerWeatherRepositories();
    registerBatteryRepository();
  });

  testWidgets('is filled while the hotspot is on, also when it was switched outside the app', (tester) async {
    await _pumpHome(tester);
    expect(_isFilled(tester), isFalse);
    expect(tester.getSemantics(_button), containsSemantics(label: 'Hotspot', isButton: true, hasToggledState: true, isToggled: false));

    hotspot.sendRead(const Right(true));
    await tester.pumpAndSettle();
    expect(_isFilled(tester), isTrue);
    expect(tester.getSemantics(_button), containsSemantics(label: 'Hotspot', isButton: true, hasToggledState: true, isToggled: true));

    // One slow read does not make it look off.
    hotspot.sendRead(Left(GDUnknownException(_error, StackTrace.empty)));
    await tester.pumpAndSettle();
    expect(_isFilled(tester), isTrue);
  });

  testWidgets('off Android the button is disabled and the hotspot is never read', (tester) async {
    await _pumpHome(tester);

    expect(find.byType(HomeHotspotActionWidget), findsNothing);
    expect(tester.widget<ButtonStyleButton>(find.ancestor(of: find.text('Hotspot'), matching: find.bySubtype<ButtonStyleButton>())).onPressed, isNull);
    expect(hotspot.isWatched, isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a tap switches to the other state, and taps meanwhile do nothing', (tester) async {
    await _pumpHome(tester);

    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(tester.widget<ButtonStyleButton>(_button).onPressed, isNull);
    await tester.tap(_button);
    hotspot.finishSwitch();
    await tester.pumpAndSettle();
    expect(hotspot.switches, [true]);
    expect(_isFilled(tester), isTrue);

    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(hotspot.switches, [true, false]);
  });

  testWidgets('without access it opens the guide, and after a grant the next tap switches', (tester) async {
    await _pumpHome(tester);
    await tester.tap(_button);
    await tester.pumpAndSettle();
    hotspot.finishSwitch(Left(GDHotspotAccessException(_error, StackTrace.empty)));
    await tester.pumpAndSettle();

    expect(find.byType(PermissionGuidePage), findsOneWidget);
    expect(find.text('Let GH Deck switch the hotspot'), findsOneWidget);
    expect(find.text('Allow restricted settings'), findsOneWidget);
    expect(find.text('Turn on GH Deck hotspot switch'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(permissions.openedSettings, [_control]);

    permissions.setStatus(_control, PermissionStatus.granted);
    await tester.pumpAndSettle();
    expect(find.byType(PermissionGuidePage), findsNothing);
    expect(hotspot.switches, [true]);

    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(hotspot.switches, [true, true]);
    hotspot.finishSwitch();
    await tester.pumpAndSettle();
    expect(_isFilled(tester), isTrue);
  });

  testWidgets('leaving the guide without a grant switches nothing', (tester) async {
    await _pumpHome(tester);
    await tester.tap(_button);
    await tester.pumpAndSettle();
    hotspot.finishSwitch(Left(GDHotspotAccessException(_error, StackTrace.empty)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.byType(PermissionGuidePage), findsNothing);
    expect(hotspot.switches, [true]);
    expect(tester.widget<ButtonStyleButton>(_button).onPressed, isNotNull);
  });

  testWidgets('any other failure says why and leaves the button as it was', (tester) async {
    await _pumpHome(tester);
    await tester.tap(_button);
    await tester.pumpAndSettle();
    hotspot.finishSwitch(Left(GDHotspotPhoneLockedException(_error, StackTrace.empty)));
    await tester.pumpAndSettle();

    expect(find.text('Unlock the phone, then try again.'), findsOneWidget);
    expect(_isFilled(tester), isFalse);
  });

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      testWidgets('the guide fits on ${screen.name} in ${locale.languageCode}', (tester) async {
        await _pumpHome(tester, locale: locale, screen: screen);
        await tester.tap(_button);
        await tester.pumpAndSettle();
        hotspot.finishSwitch(Left(GDHotspotAccessException(_error, StackTrace.empty)));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(PermissionGuidePage), findsOneWidget);
      });
    }
  }
}

final Finder _button = find.descendant(of: find.byType(HomeHotspotActionWidget), matching: find.bySubtype<ButtonStyleButton>());

bool _isFilled(WidgetTester tester) => tester.widget<ButtonStyleButton>(_button).style?.backgroundColor?.resolve({}) == tester.element(_button).gdColors.text;

Future<void> _pumpHome(WidgetTester tester, {Locale locale = const Locale('en'), TestScreen screen = TestScreen.design}) async {
  setTestScreen(tester, screen);
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await loadAppFonts(tester);
  await tester.pumpWidget(const GHDeckApp());
  await tester.pumpAndSettle();
}
