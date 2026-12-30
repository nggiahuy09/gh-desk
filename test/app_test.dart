import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/routes/router.dart';
import 'package:gh_deck/src/features/home/presentation/views/home_page.dart';
import 'package:gh_deck/src/shared/locale/domain/entities/locale_preference_enum.dart';
import 'package:gh_deck/src/shared/locale/presentation/blocs/app_locale_bloc.dart';
import 'package:go_router/go_router.dart';

import 'helpers/fake_battery_repo.dart';
import 'helpers/fake_clock_repo.dart';
import 'helpers/fake_feature_registry.dart';
import 'helpers/fake_hotspot_repo.dart';
import 'helpers/fake_locale_repo.dart';
import 'helpers/fake_network_repo.dart';
import 'helpers/fake_reminder_repo.dart';
import 'helpers/fake_water_repo.dart';
import 'helpers/fake_weather_repo.dart';

// The Home date, which follows the app language.
const _dateEn = 'Tuesday, 8 December';
const _dateVi = 'Thứ Ba, 8 tháng 12';

void main() {
  setUp(() {
    registerFeatureRegistry(const [], FakeFeatureRegistryRepository());
    registerClockRepository();
    registerHotspotRepository();
    registerNetworkRepository();
    registerReminderRepository();
    registerWaterRepository();
    registerWeatherRepositories();
    registerBatteryRepository();
  });

  testWidgets('GHDeckApp boots on the home route before the language is read', (tester) async {
    registerLocaleRepository(FakeLocaleRepository());

    await tester.pumpWidget(const GHDeckApp());

    expect(find.byType(HomePage), findsOneWidget);
    expect(GoRouter.of(tester.element(find.byType(HomePage))).state.matchedLocation, GDRoutes.home);
  });

  group('following the phone', () {
    setUp(() => registerLocaleRepository(FakeLocaleRepository()));

    testWidgets('a phone set to Vietnamese shows the app in Vietnamese', (tester) async {
      _setPhoneLocales(tester, const [Locale('vi', 'VN')]);

      await _pumpApp(tester);

      expect(find.text(_dateVi), findsOneWidget);
      expect(Localizations.localeOf(tester.element(find.byType(HomePage))), const Locale('vi'));
    });

    testWidgets('a phone set to English shows the app in English', (tester) async {
      _setPhoneLocales(tester, const [Locale('en', 'GB')]);

      await _pumpApp(tester);

      expect(find.text(_dateEn), findsOneWidget);
      expect(Localizations.localeOf(tester.element(find.byType(HomePage))), const Locale('en'));
    });

    testWidgets('a phone language the app does not support falls back to English', (tester) async {
      _setPhoneLocales(tester, const [Locale('fr', 'FR')]);

      await _pumpApp(tester);

      expect(find.text(_dateEn), findsOneWidget);
    });

    testWidgets('Vietnamese is picked when it is the first supported language in the phone list', (tester) async {
      _setPhoneLocales(tester, const [Locale('fr', 'FR'), Locale('vi', 'VN'), Locale('en', 'US')]);

      await _pumpApp(tester);

      expect(find.text(_dateVi), findsOneWidget);
    });
  });

  group('a language picked in Settings', () {
    testWidgets('Vietnamese wins over an English phone', (tester) async {
      _setPhoneLocales(tester, const [Locale('en', 'US')]);
      registerLocaleRepository(FakeLocaleRepository(stored: LocalePreference.vietnamese));

      await _pumpApp(tester);

      expect(find.text(_dateVi), findsOneWidget);
    });

    testWidgets('English wins over a Vietnamese phone', (tester) async {
      _setPhoneLocales(tester, const [Locale('vi', 'VN')]);
      registerLocaleRepository(FakeLocaleRepository(stored: LocalePreference.english));

      await _pumpApp(tester);

      expect(find.text(_dateEn), findsOneWidget);
    });

    testWidgets('applies at once, and System goes back to the phone language', (tester) async {
      _setPhoneLocales(tester, const [Locale('en', 'US')]);
      registerLocaleRepository(FakeLocaleRepository());
      await _pumpApp(tester);

      tester.element(find.byType(HomePage)).read<AppLocaleBloc>().add(const AppLocaleChangeEvent(LocalePreference.vietnamese));
      await tester.pumpAndSettle();
      expect(find.text(_dateVi), findsOneWidget);

      tester.element(find.byType(HomePage)).read<AppLocaleBloc>().add(const AppLocaleChangeEvent(LocalePreference.system));
      await tester.pumpAndSettle();
      expect(find.text(_dateEn), findsOneWidget);
    });
  });
}

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const GHDeckApp());
  await tester.pumpAndSettle();
}

void _setPhoneLocales(WidgetTester tester, List<Locale> locales) {
  tester.platformDispatcher.localesTestValue = locales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}
