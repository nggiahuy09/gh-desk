import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/routes/router.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/settings/presentation/views/settings_page.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_city_entity.dart';
import 'package:gh_deck/src/shared/location/domain/entities/location_entity.dart';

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

const _daNang = WeatherCityEntity(name: 'Đà Nẵng', latitude: 16.06778, longitude: 108.22083, region: 'Việt Nam');
const _daNu = WeatherCityEntity(name: 'Da Nu', latitude: 17.03724, longitude: 97.3739, region: 'Mon State');

void main() {
  late FakeLocationRepository location;
  late FakeWeatherRepository weather;

  setUp(() {
    location = FakeLocationRepository();
    weather = FakeWeatherRepository()..answerSearch(const Right([_daNang, _daNu]));
    registerLocaleRepository(FakeLocaleRepository());
    registerFeatureRegistry(const [], FakeFeatureRegistryRepository());
    registerClockRepository();
    registerHotspotRepository();
    registerNetworkRepository();
    registerReminderRepository();
    registerWaterRepository();
    registerWeatherRepositories(location: location, weather: weather);
    registerBatteryRepository();
  });

  testWidgets('before typing it offers only Use my location and asks for two letters', (tester) async {
    await _pumpSearch(tester);

    expect(find.text('Use my location'), findsOneWidget);
    expect(find.text('Type at least 2 letters'), findsOneWidget);
  });

  testWidgets('typing shows the matches with their region, in the app language', (tester) async {
    await _pumpSearch(tester);

    await _type(tester, 'Da N');

    expect(find.text('Đà Nẵng · Việt Nam', findRichText: true), findsOneWidget);
    expect(find.text('Da Nu · Mon State', findRichText: true), findsOneWidget);
    expect(find.text('Results from Open-Meteo · tap one to choose'), findsOneWidget);
    expect(weather.searches, [('en', 'Da N')]);
  });

  testWidgets('nothing matching, and a failed search, say so', (tester) async {
    weather.answerSearch(const Right([]));
    await _pumpSearch(tester);
    await _type(tester, 'zzqxw');
    expect(find.text('No matching places'), findsOneWidget);

    weather.answerSearch(Left(GDNetworkException(StateError('offline'), StackTrace.empty)));
    await _type(tester, 'zzqxwy');
    expect(find.text("Couldn't connect. Check the internet connection."), findsOneWidget);
  });

  testWidgets('clear empties the field and goes back to the hint', (tester) async {
    await _pumpSearch(tester);
    await _type(tester, 'Da N');

    await tester.tap(find.byTooltip('Clear'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Da N'), findsNothing);
    expect(find.text('Type at least 2 letters'), findsOneWidget);
  });

  testWidgets('picking a city saves it and goes back to Settings, which shows it', (tester) async {
    await tester.pumpWidget(const GHDeckApp(initialLocation: GDRoutes.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weather'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hà Nội'));
    await tester.pumpAndSettle();

    await _type(tester, 'Da N');
    await tester.tap(find.text('Đà Nẵng · Việt Nam', findRichText: true));
    await tester.pumpAndSettle();

    expect(location.saves, [const CityLocationEntity(latitude: 16.06778, longitude: 108.22083, name: 'Đà Nẵng')]);
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.text('Đà Nẵng'), findsOneWidget);
  });

  testWidgets('Use my location goes back to the phone position', (tester) async {
    await _pumpSearch(tester);

    await tester.tap(find.text('Use my location'));
    await tester.pumpAndSettle();

    expect(location.saves, [null]);
  });

  testWidgets('a failed save stays on the search with a brief error', (tester) async {
    location.answerSave(Left(GDUnknownException(StateError('disk'), StackTrace.empty)));
    await _pumpSearch(tester);

    await tester.tap(find.text('Use my location'));
    await tester.pump();

    expect(find.text("Couldn't save the place. Please try again."), findsOneWidget);
  });

  // GHD-025 is done when changing the city updates Home.
  testWidgets('a city picked from Home through Settings shows on the Home weather row', (tester) async {
    await tester.pumpWidget(const GHDeckApp());
    await tester.pumpAndSettle();
    expect(find.text('Partly cloudy · Hà Nội'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weather'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hà Nội'));
    await tester.pumpAndSettle();
    await _type(tester, 'Da N');
    await tester.tap(find.text('Đà Nẵng · Việt Nam', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Partly cloudy · Đà Nẵng'), findsOneWidget);
  });

  testWidgets('shows in Vietnamese and searches in Vietnamese', (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('vi')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await _pumpSearch(tester);

    await _type(tester, 'Da N');

    expect(find.text('Dùng vị trí của tôi'), findsOneWidget);
    expect(weather.searches, [('vi', 'Da N')]);
  });

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      testWidgets('lays out without overflow on ${screen.name} in ${locale.languageCode}', (tester) async {
        setTestScreen(tester, screen);
        tester.platformDispatcher.localesTestValue = [locale];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await loadAppFonts(tester);
        await _pumpSearch(tester);

        await _type(tester, 'Da N');

        expect(tester.takeException(), isNull);
      });
    }
  }
}

Future<void> _pumpSearch(WidgetTester tester) async {
  await tester.pumpWidget(const GHDeckApp(initialLocation: GDRoutes.citySearch));
  await tester.pumpAndSettle();
}

// Waits out the typing pause before the search runs.
Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pumpAndSettle();
}
