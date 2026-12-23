import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/routes/router.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_preferences_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_refresh_interval_enum.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_temperature_unit_enum.dart';
import 'package:gh_deck/src/features/weather/presentation/views/city_search_page.dart';

import '../../../../../helpers/app_fonts.dart';
import '../../../../../helpers/fake_battery_repo.dart';
import '../../../../../helpers/fake_clock_repo.dart';
import '../../../../../helpers/fake_feature_registry.dart';
import '../../../../../helpers/fake_locale_repo.dart';
import '../../../../../helpers/fake_reminder_repo.dart';
import '../../../../../helpers/fake_water_repo.dart';
import '../../../../../helpers/fake_weather_repo.dart';
import '../../../../../helpers/test_screen.dart';

void main() {
  late FakeLocationRepository location;
  late FakeWeatherRepository weather;

  setUp(() {
    location = FakeLocationRepository();
    weather = FakeWeatherRepository();
    registerLocaleRepository(FakeLocaleRepository());
    registerFeatureRegistry(const [], FakeFeatureRegistryRepository());
    registerClockRepository();
    registerReminderRepository();
    registerWaterRepository();
    registerWeatherRepositories(location: location, weather: weather);
    registerBatteryRepository();
  });

  testWidgets('shows the picked city, the unit and the refresh interval', (tester) async {
    await _openWeather(tester);

    expect(find.text('Weather'), findsNWidgets(2));
    expect(find.text('Hà Nội'), findsOneWidget);
    expect(find.text('°C'), findsOneWidget);
    expect(find.text('°F'), findsOneWidget);
    expect(find.text('15m'), findsOneWidget);
    expect(find.text('30m'), findsOneWidget);
    expect(find.text('1h'), findsOneWidget);
  });

  testWidgets('the phone position shows as Current location', (tester) async {
    await location.useDeviceLocation();
    await _openWeather(tester);

    expect(find.text('Current location'), findsOneWidget);
  });

  testWidgets('picking a unit or an interval saves it with the other choice kept', (tester) async {
    await _openWeather(tester);

    await tester.tap(find.text('°F'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1h'));
    await tester.pumpAndSettle();

    expect(weather.savedPreferences, const [
      WeatherPreferencesEntity(unit: WeatherTemperatureUnit.fahrenheit),
      WeatherPreferencesEntity(refreshInterval: WeatherRefreshInterval.hour, unit: WeatherTemperatureUnit.fahrenheit),
    ]);
  });

  testWidgets('a failed save shows a brief error', (tester) async {
    weather.answerSave(Left(GDUnknownException(StateError('disk'), StackTrace.empty)));
    await _openWeather(tester);

    await tester.tap(find.text('°F'));
    await tester.pump();

    expect(find.text("Couldn't save the weather settings. Please try again."), findsOneWidget);
  });

  testWidgets('tapping the place opens the city search', (tester) async {
    await _openWeather(tester);

    await tester.tap(find.text('Hà Nội'));
    await tester.pumpAndSettle();

    expect(find.byType(CitySearchPage), findsOneWidget);
  });

  testWidgets('shows in Vietnamese', (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('vi')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await location.useDeviceLocation();
    await _openWeather(tester);

    expect(find.text('Vị trí hiện tại'), findsOneWidget);
    expect(find.text('Làm mới mỗi'), findsOneWidget);
    expect(find.text('15p'), findsOneWidget);
  });

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      testWidgets('lays out without overflow on ${screen.name} in ${locale.languageCode}', (tester) async {
        setTestScreen(tester, screen);
        tester.platformDispatcher.localesTestValue = [locale];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await loadAppFonts(tester);

        await _openWeather(tester);

        expect(tester.takeException(), isNull);
      });
    }
  }
}

Future<void> _openWeather(WidgetTester tester) async {
  await tester.pumpWidget(const GHDeckApp(initialLocation: GDRoutes.settings));
  await tester.pumpAndSettle();
  await tester.tap(find.byWidgetPredicate((widget) => widget is Text && (widget.data == 'Weather' || widget.data == 'Thời tiết')).first);
  await tester.pumpAndSettle();
}
