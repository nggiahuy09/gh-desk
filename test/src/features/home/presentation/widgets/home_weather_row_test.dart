import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/src/features/shell/presentation/views/shell_view.dart';
import 'package:gh_deck/src/features/weather/domain/entities/air_quality_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/current_weather_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_condition_enum.dart';
import 'package:gh_deck/src/shared/location/domain/entities/location_entity.dart';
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

final _cause = StateError('cause');

// Fetched at 07:12 while the design time is 09:41, and served again because the refresh failed.
final CurrentWeatherEntity _staleWeather = CurrentWeatherEntity(
  condition: WeatherCondition.rain,
  fetchedAt: DateTime(2026, 12, 8, 7, 12),
  temperatureCelsius: 18.4,
  isDay: false,
  isStale: true,
);

// Goldens are compared on Linux only (CI); WIDGET_GUIDE says how to re-record them.
void main() {
  setUp(() {
    registerLocaleRepository(FakeLocaleRepository());
    // The location guide a tap on the permission error opens reads it.
    registerFeatureRegistry(const [], FakeFeatureRegistryRepository(), FakePermissionRepository({PermissionKind.location: PermissionStatus.denied}));
    registerClockRepository();
    registerHotspotRepository();
    registerNetworkRepository();
    registerReminderRepository();
    registerWaterRepository();
    registerBatteryRepository();
  });

  testWidgets('the design weather shows its temperature, condition, city and AQI', (tester) async {
    registerWeatherRepositories();
    await _pumpHome(tester);

    expect(find.text('27°'), findsOneWidget);
    expect(find.text('Partly cloudy · Hà Nội'), findsOneWidget);
    expect(find.text('AQI 86'), findsOneWidget);
  });

  testWidgets('the phone position says Current location; a failed AQI is left out', (tester) async {
    final location = FakeLocationRepository()..answer(const Right(DeviceLocationEntity(latitude: 21.03, longitude: 105.85)));
    final weather = FakeWeatherRepository()..answerAirQuality(Left(GDNetworkException(_cause, StackTrace.empty)));
    registerWeatherRepositories(location: location, weather: weather);
    await _pumpHome(tester);

    expect(find.text('Partly cloudy · Current location'), findsOneWidget);
    expect(find.textContaining('AQI'), findsNothing);
  });

  testWidgets('loading shows a placeholder until the first weather arrives', (tester) async {
    registerWeatherRepositories(location: FakeLocationRepository.pending());
    await _pumpHome(tester);

    expect(find.text('--°'), findsOneWidget);
    expect(find.text('Getting the weather…'), findsOneWidget);
    await expectLater(find.byType(ShellView), matchesGoldenFile('goldens/home_weather_loading.png'));
  });

  testWidgets('stale weather is dimmed and says when it was fetched', (tester) async {
    final weather = FakeWeatherRepository()
      ..answerWeather(Right(_staleWeather))
      ..answerAirQuality(Right(AirQualityEntity(DateTime(2026, 12, 8, 7), 42, isStale: true)));
    registerWeatherRepositories(weather: weather);
    await _pumpHome(tester);

    expect(find.text('18°'), findsOneWidget);
    expect(find.text('Rain · updated 07:12'), findsOneWidget);
    expect(find.text('AQI 42'), findsOneWidget);
    await expectLater(find.byType(ShellView), matchesGoldenFile('goldens/home_weather_stale.png'));
  });

  testWidgets('a missing location permission says so, and a tap opens its steps', (tester) async {
    final location = FakeLocationRepository()..answer(Left(GDLocationPermissionException(_cause, StackTrace.empty)));
    registerWeatherRepositories(location: location);
    await _pumpHome(tester);

    expect(find.text('Allow location for weather'), findsOneWidget);
    await expectLater(find.byType(ShellView), matchesGoldenFile('goldens/home_weather_error.png'));

    await tester.tap(find.text('Allow location for weather'));
    await tester.pumpAndSettle();

    expect(find.byType(PermissionGuidePage), findsOneWidget);
    expect(find.text('Let GH Deck use your location'), findsOneWidget);
  });

  testWidgets('being offline with nothing stored says so, and a tap does nothing', (tester) async {
    final weather = FakeWeatherRepository()..answerWeather(Left(GDNetworkException(_cause, StackTrace.empty)));
    registerWeatherRepositories(weather: weather);
    await _pumpHome(tester);

    await tester.tap(find.text('Offline, no weather yet'));
    await tester.pumpAndSettle();

    expect(find.byType(PermissionGuidePage), findsNothing);
  });

  testWidgets('shows in Vietnamese', (tester) async {
    final weather = FakeWeatherRepository()..answerWeather(Right(_staleWeather));
    registerWeatherRepositories(weather: weather);
    tester.platformDispatcher.localesTestValue = [const Locale('vi')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await _pumpHome(tester);

    expect(find.text('Mưa · cập nhật 07:12'), findsOneWidget);
  });
}

Future<void> _pumpHome(WidgetTester tester) async {
  setTestScreen(tester, TestScreen.design);
  await loadAppFonts(tester);
  await tester.pumpWidget(const GHDeckApp());
  await tester.pumpAndSettle();
}
