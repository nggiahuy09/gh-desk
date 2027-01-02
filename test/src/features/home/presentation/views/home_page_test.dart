import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/home/presentation/views/home_page.dart';
import 'package:gh_deck/src/features/home/presentation/widgets/home_tile_widget.dart';
import 'package:gh_deck/src/features/settings/presentation/views/settings_page.dart';
import 'package:gh_deck/src/features/water/domain/entities/water_preferences_entity.dart';
import 'package:gh_deck/src/features/water/presentation/widgets/water_card_widget.dart';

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

final _failure = GDUnknownException(StateError('timer'), StackTrace.empty);

void main() {
  late FakeClockRepository clock;

  setUp(() {
    registerLocaleRepository(FakeLocaleRepository());
    registerFeatureRegistry(const [], FakeFeatureRegistryRepository());
    clock = FakeClockRepository();
    registerClockRepository(clock);
    registerHotspotRepository();
    registerNetworkRepository();
    registerReminderRepository();
    registerWeatherRepositories();
    registerBatteryRepository();
  });

  testWidgets('shows the clock, weather, battery and the four tiles in English', (tester) async {
    await _pumpHome(tester, const Locale('en'));

    expect(find.text('09:41'), findsOneWidget);
    expect(find.text('Tuesday, 8 December'), findsOneWidget);
    expect(find.text('3 new'), findsOneWidget);
    expect(find.text('Partly cloudy · Hà Nội'), findsOneWidget);
    expect(find.text('Charging · 31°C'), findsOneWidget);
    expect(find.text('Full ~11:05'), findsOneWidget);
    expect(find.byType(HomeTileWidget), findsNWidgets(4));
    expect(find.text('Resets in 1h 52m'), findsOneWidget);
    expect(find.text('RAM 11.2 / 16 GB · up 3d 4h'), findsOneWidget);
    expect(find.text('0.75 L left'), findsOneWidget);
    expect(find.text('Today\u00a01.4\u00a0GB · Month\u00a038\u00a0GB'), findsOneWidget);
    expect(find.textContaining('1.25'), findsOneWidget);
  });

  testWidgets('shows the same in Vietnamese, with Vietnamese dates, numbers and durations', (tester) async {
    await _pumpHome(tester, const Locale('vi'));

    expect(find.text('Thứ Ba, 8 tháng 12'), findsOneWidget);
    expect(find.text('3 mới'), findsOneWidget);
    expect(find.text('Ít mây · Hà Nội'), findsOneWidget);
    expect(find.text('Đầy lúc ~11:05'), findsOneWidget);
    expect(find.text('Làm mới sau 1g 52p'), findsOneWidget);
    expect(find.text('RAM 11,2 / 16 GB · chạy 3n 4g'), findsOneWidget);
    expect(find.text('Còn 0,75 L'), findsOneWidget);
    expect(find.text('Hôm\u00a0nay\u00a01,4\u00a0GB · Tháng\u00a038\u00a0GB'), findsOneWidget);
    expect(find.textContaining('1,25'), findsOneWidget);
  });

  testWidgets('the clock follows each tick, and the date moves on at midnight', (tester) async {
    await _pumpHome(tester, const Locale('en'));

    clock.tick(DateTime(2026, 12, 8, 9, 42));
    await tester.pumpAndSettle();
    expect(find.text('09:42'), findsOneWidget);
    expect(find.text('Tuesday, 8 December'), findsOneWidget);

    clock.tick(DateTime(2026, 12, 9));
    await tester.pumpAndSettle();
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('Wednesday, 9 December'), findsOneWidget);
  });

  testWidgets('a tick rebuilds only the time and date, not the panels beside them', (tester) async {
    await _pumpHome(tester, const Locale('en'));
    final statusRow = tester.widget(find.text('3 new'));
    final weather = tester.widget(find.text('Partly cloudy · Hà Nội'));
    final tile = tester.widget(find.byType(HomeTileWidget).first);

    clock.tick(DateTime(2026, 12, 8, 9, 42));
    await tester.pumpAndSettle();

    expect(find.text('09:42'), findsOneWidget);
    // A parent that rebuilt would have made new widget instances.
    expect(tester.widget(find.text('3 new')), same(statusRow));
    expect(tester.widget(find.text('Partly cloudy · Hà Nội')), same(weather));
    expect(tester.widget(find.byType(HomeTileWidget).first), same(tile));
  });

  testWidgets('a failed tick shows --:-- without a date and keeps the layout; the next tick shows the time again', (tester) async {
    await _pumpHome(tester, const Locale('vi'));
    final timeTop = tester.getTopLeft(find.text('09:41')).dy;

    clock.emitFailure(_failure);
    await tester.pumpAndSettle();
    expect(find.text('--:--'), findsOneWidget);
    expect(find.text('Thứ Ba, 8 tháng 12'), findsNothing);
    expect(tester.getTopLeft(find.text('--:--')).dy, timeTop);

    clock.tick(DateTime(2026, 12, 8, 9, 43));
    await tester.pumpAndSettle();
    expect(find.text('09:43'), findsOneWidget);
    expect(find.text('Thứ Ba, 8 tháng 12'), findsOneWidget);
  });

  testWidgets('a glass logged from the water tile changes the tile at once, and Undo takes it back', (tester) async {
    await withClock(Clock.fixed(designNow), () async {
      await _pumpHome(tester, const Locale('en'));
      await tester.tap(find.text('Water'));
      await tester.pumpAndSettle();
      expect(find.byType(WaterCardWidget), findsOneWidget);

      await tester.tap(find.text('+500 ml'));
      await tester.pumpAndSettle();
      expect(find.text('7 / 8'), findsOneWidget);
      expect(find.text('0.25 L left'), findsOneWidget);

      await tester.tap(find.text('Undo 500 ml'));
      await tester.pumpAndSettle();
      expect(find.text('5 / 8'), findsOneWidget);
      expect(find.text('0.75 L left'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(WaterCardWidget), findsNothing);
    });
  });

  testWidgets('the water tile says when the goal is reached', (tester) async {
    await _pumpHome(tester, const Locale('en'), water: FakeWaterRepository(preferences: const WaterPreferencesEntity(goalMl: 1250)));

    expect(find.text('Goal reached'), findsOneWidget);
    expect(find.text('5 / 5'), findsOneWidget);
  });

  testWidgets('water that cannot be read shows no amount, and the tile does not open the card', (tester) async {
    await _pumpHome(tester, const Locale('en'), water: FakeWaterRepository(readFailure: _failure));
    expect(find.text('Water unavailable'), findsOneWidget);
    expect(find.text('--'), findsOneWidget);

    await tester.tap(find.text('Water'));
    await tester.pumpAndSettle();

    expect(find.byType(WaterCardWidget), findsNothing);
  });

  testWidgets('off Android the Apps quick action is disabled', (tester) async {
    await _pumpHome(tester, const Locale('en'));

    expect(_quickAction(tester, 'Apps').onPressed, isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('the Settings quick action opens Settings', (tester) async {
    await _pumpHome(tester, const Locale('en'));

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsPage), findsOneWidget);
  });

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      testWidgets('lays out without overflow on ${screen.name} in ${locale.languageCode}', (tester) async {
        setTestScreen(tester, screen);

        await _pumpHome(tester, locale);

        expect(tester.takeException(), isNull);
        expect(find.byType(HomePage), findsOneWidget);
        expect(find.byType(HomeTileWidget), findsNWidgets(4));
        // Small phones drop tile captions.
        expect(find.textContaining(locale.languageCode == 'vi' ? 'Hôm\u00a0nay' : 'Today'), screen == TestScreen.smallPhone ? findsNothing : findsOneWidget);
      });
    }
  }
}

ButtonStyleButton _quickAction(WidgetTester tester, String label) => tester.widget(find.ancestor(of: find.text(label), matching: find.bySubtype<ButtonStyleButton>()));

Future<void> _pumpHome(WidgetTester tester, Locale locale, {FakeWaterRepository? water}) async {
  registerWaterRepository(water);
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await loadAppFonts(tester);
  await tester.pumpWidget(const GHDeckApp());
  await tester.pumpAndSettle();
}
