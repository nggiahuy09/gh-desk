import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/kiosk_api.g.dart';
import 'package:gh_deck/base/routes/router.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/home/presentation/views/home_page.dart';
import 'package:gh_deck/src/features/launcher/data/datasources/launcher_platform_datasrc.dart';
import 'package:gh_deck/src/features/launcher/data/repositories/launcher_repo_impl.dart';
import 'package:gh_deck/src/features/launcher/domain/repositories/launcher_repo.dart';
import 'package:gh_deck/src/features/settings/presentation/views/settings_page.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_module_entity.dart';
import 'package:gh_deck/src/shared/locale/domain/entities/locale_preference_enum.dart';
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

const _clock = FeatureModuleEntity(dependsOn: [], id: 'clock', enabledByDefault: true, title: _clockTitle);
const _pcLink = FeatureModuleEntity(dependsOn: [], id: 'pcLink', enabledByDefault: false, title: _pcLinkTitle);
const _macroPad = FeatureModuleEntity(dependsOn: ['pcLink'], id: 'macroPad', enabledByDefault: true, title: _macroPadTitle);
const List<FeatureModuleEntity> _modules = [_clock, _pcLink, _macroPad];

const _phoneNotifications = FeatureModuleEntity(
  dependsOn: [],
  id: 'phoneNotifications',
  enabledByDefault: false,
  title: _phoneNotificationsTitle,
  permissions: [PermissionKind.notificationAccess],
);

final _failure = GDUnknownException(StateError('disk'), StackTrace.empty);

void main() {
  late FakeFeatureRegistryRepository repository;
  late FakeLocaleRepository localeRepository;

  setUp(() {
    repository = FakeFeatureRegistryRepository();
    localeRepository = FakeLocaleRepository();
    registerLocaleRepository(localeRepository);
    registerClockRepository();
    registerHotspotRepository();
    registerNetworkRepository();
    registerReminderRepository();
    registerWaterRepository();
    registerWeatherRepositories();
    registerBatteryRepository();
  });

  testWidgets('every registered module shows with its switch, and the summary counts the active ones', (tester) async {
    registerFeatureRegistry(_modules, repository);

    await _pumpSettings(tester);

    expect(find.text('Modules'), findsNWidgets(2));
    expect(find.text('1 of 3 on · off = no service, no page'), findsOneWidget);
    expect(_switchOf(tester, 'Clock & weather').value, isTrue);
    expect(_switchOf(tester, 'Computer link').value, isFalse);
  });

  testWidgets('a module whose dependency is off says so and its switch is locked', (tester) async {
    registerFeatureRegistry(_modules, repository);

    await _pumpSettings(tester);

    expect(find.text('Turn on Computer link first'), findsOneWidget);
    final macroPad = _switchOf(tester, 'Macro pad');
    expect(macroPad.value, isTrue);
    expect(macroPad.onChanged, isNull);
    expect(_switchOf(tester, 'Clock & weather').onChanged, isNotNull);
  });

  testWidgets('switching a module on stores it and unlocks the modules that need it', (tester) async {
    registerFeatureRegistry(_modules, repository);
    await _pumpSettings(tester);

    await tester.tap(find.byWidget(_switchOf(tester, 'Computer link')));
    await tester.pumpAndSettle();

    expect(repository.writes, [('pcLink', true)]);
    expect(_switchOf(tester, 'Computer link').value, isTrue);
    expect(find.text('Turn on Computer link first'), findsNothing);
    expect(find.text('3 of 3 on · off = no service, no page'), findsOneWidget);
  });

  testWidgets('a switch that fails to save stays as it was and shows a message', (tester) async {
    repository = FakeFeatureRegistryRepository(_failure);
    registerFeatureRegistry(_modules, repository);
    await _pumpSettings(tester);

    await tester.tap(find.byWidget(_switchOf(tester, 'Clock & weather')));
    await tester.pumpAndSettle();

    expect(_switchOf(tester, 'Clock & weather').value, isTrue);
    expect(find.text("Couldn't save the change. Please try again."), findsOneWidget);
  });

  testWidgets('no registered modules shows the empty message', (tester) async {
    registerFeatureRegistry(const [], repository);

    await _pumpSettings(tester);

    expect(find.text('No modules yet.'), findsOneWidget);
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('a failed read shows the error message instead of the list', (tester) async {
    registerFeatureRegistry(_modules, repository);
    await _pumpSettings(tester);

    repository.emitFailure(_failure);
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load the modules. Please try again."), findsOneWidget);
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('a phone set to Vietnamese shows Settings in Vietnamese', (tester) async {
    _setPhoneLocales(tester, const [Locale('vi', 'VN')]);
    registerFeatureRegistry(_modules, repository);

    await _pumpSettings(tester);

    expect(find.text('Màn chính'), findsOneWidget);
    expect(find.text('Tính năng'), findsNWidgets(2));
    expect(find.text('Bật 1/3 · tắt = không chạy, ẩn trang'), findsOneWidget);
    expect(find.text('Cần bật Kết nối máy tính trước'), findsOneWidget);
  });

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      testWidgets('lays out without overflow on ${screen.name} in ${locale.languageCode}', (tester) async {
        setTestScreen(tester, screen);
        _setPhoneLocales(tester, [locale]);
        registerFeatureRegistry(_modules, repository);

        await _pumpSettings(tester);

        expect(tester.takeException(), isNull);
        expect(find.byType(Switch), findsNWidgets(_modules.length));
      });
    }
  }

  group('Display', () {
    late _FakeKioskApi kiosk;

    setUp(() {
      kiosk = _FakeKioskApi();
      _registerLauncher(kiosk);
    });

    testWidgets('opens from the side menu with the language following the phone', (tester) async {
      registerFeatureRegistry(_modules, repository);
      await _pumpSettings(tester);

      await _openDisplay(tester);

      expect(find.text('Display'), findsNWidgets(2));
      expect(find.text('Language'), findsOneWidget);
      expect(_selectedLanguage(tester), 'System');
      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('picking VI stores it and shows Settings in Vietnamese at once', (tester) async {
      registerFeatureRegistry(_modules, repository);
      await _pumpSettings(tester);
      await _openDisplay(tester);

      await tester.tap(find.text('VI'));
      await tester.pumpAndSettle();

      expect(localeRepository.writes, [LocalePreference.vietnamese]);
      expect(find.text('Hiển thị'), findsNWidgets(2));
      expect(find.text('Ngôn ngữ'), findsOneWidget);
      expect(_selectedLanguage(tester), 'VI');

      await tester.tap(find.text('Hệ thống'));
      await tester.pumpAndSettle();

      expect(localeRepository.writes, [LocalePreference.vietnamese, LocalePreference.system]);
      expect(find.text('Language'), findsOneWidget);
      expect(_selectedLanguage(tester), 'System');
    });

    testWidgets('the language already shown cannot be picked again', (tester) async {
      registerFeatureRegistry(_modules, repository);
      await _pumpSettings(tester);
      await _openDisplay(tester);

      await tester.tap(find.text('System'));
      await tester.pumpAndSettle();

      expect(localeRepository.writes, isEmpty);
    });

    testWidgets('a language that fails to save stays as it was and shows a message', (tester) async {
      await getIt.reset();
      _registerLauncher(kiosk);
      localeRepository = FakeLocaleRepository(writeFailure: _failure);
      registerLocaleRepository(localeRepository);
      registerFeatureRegistry(_modules, repository);
      await _pumpSettings(tester);
      await _openDisplay(tester);

      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();

      expect(localeRepository.writes, [LocalePreference.english]);
      expect(_selectedLanguage(tester), 'System');
      expect(find.text("Couldn't change the language. Please try again."), findsOneWidget);
    });

    for (final screen in TestScreen.values) {
      for (final locale in GDLocalizations.supportedLocales) {
        testWidgets('lays out without overflow on ${screen.name} in ${locale.languageCode}', (tester) async {
          setTestScreen(tester, screen);
          _setPhoneLocales(tester, [locale]);
          registerFeatureRegistry(_modules, repository);
          await _pumpSettings(tester);

          await _openDisplay(tester);

          expect(tester.takeException(), isNull);
          // Six menu items (back, Modules, Display, Reminders, Weather, Battery), the Home button row and the three language segments.
          expect(find.byType(InkWell), findsNWidgets(10));
        });
      }
    }

    testWidgets('the Home button row opens the phone page, and shows the choice made there on the way back', (tester) async {
      registerFeatureRegistry(_modules, repository);
      await _pumpSettings(tester);
      await _openDisplay(tester);
      expect(find.text('Opens another app'), findsOneWidget);
      expect(tester.getSemantics(find.text('Home button')), containsSemantics(hasTapAction: true, label: 'Home button\nOpens another app'));

      await tester.tap(find.text('Home button'));
      await tester.pumpAndSettle();
      expect(kiosk.openCount, 1);

      kiosk.isDefault = true;
      _leaveAndResume(tester);
      await tester.pumpAndSettle();
      expect(find.text('Opens GH Deck'), findsOneWidget);
      expect(find.text('Opens another app'), findsNothing);
    });

    testWidgets('a launcher that cannot be read shows no value, and the row still opens the phone page', (tester) async {
      kiosk.failure = PlatformException(code: 'channel-error');
      registerFeatureRegistry(_modules, repository);
      await _pumpSettings(tester);
      await _openDisplay(tester);
      expect(find.text('Home button'), findsOneWidget);
      expect(find.textContaining('Opens'), findsNothing);

      // The same failure twice: the message shows each time.
      for (var tries = 0; tries < 2; tries++) {
        await tester.tap(find.text('Home button'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text("Couldn't open the phone's settings. Please try again."), findsOneWidget);
        await tester.pumpAndSettle(const Duration(seconds: 5));
        expect(find.text("Couldn't open the phone's settings. Please try again."), findsNothing);
      }

      kiosk.failure = null;
      await tester.tap(find.text('Home button'));
      await tester.pumpAndSettle();
      expect(kiosk.openCount, 1);
    });

    testWidgets('off Android there is no Home button row', (tester) async {
      registerFeatureRegistry(_modules, repository);
      await _pumpSettings(tester);
      await _openDisplay(tester);

      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Home button'), findsNothing);
      expect(kiosk.checkCount, 0);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });

  group('a module that needs a permission', () {
    testWidgets('shows what it needs, a grant button and its switch off', (tester) async {
      registerFeatureRegistry(const [_phoneNotifications], repository, FakePermissionRepository({PermissionKind.notificationAccess: PermissionStatus.blocked}));

      await _pumpSettings(tester);

      expect(find.text('Needs Notification access'), findsOneWidget);
      expect(find.text('Grant access'), findsOneWidget);
      expect(_switchOf(tester, 'Phone notifications').value, isFalse);
    });

    testWidgets('switching it on opens the guide; a grant there switches it on', (tester) async {
      final permissions = FakePermissionRepository({PermissionKind.notificationAccess: PermissionStatus.blocked});
      registerFeatureRegistry(const [_phoneNotifications], repository, permissions);
      await _pumpSettings(tester);

      await tester.tap(find.byWidget(_switchOf(tester, 'Phone notifications')));
      await tester.pumpAndSettle();
      expect(find.byType(PermissionGuidePage), findsOneWidget);
      expect(repository.writes, isEmpty);

      permissions.setStatus(PermissionKind.notificationAccess, PermissionStatus.granted);
      await tester.pumpAndSettle();

      expect(find.byType(PermissionGuidePage), findsNothing);
      expect(repository.writes, [('phoneNotifications', true)]);
      expect(_switchOf(tester, 'Phone notifications').value, isTrue);
      expect(find.text('Needs Notification access'), findsNothing);
    });

    testWidgets('leaving the guide without the permission keeps it off and saves nothing', (tester) async {
      registerFeatureRegistry(const [_phoneNotifications], repository, FakePermissionRepository({PermissionKind.notificationAccess: PermissionStatus.blocked}));
      await _pumpSettings(tester);

      await tester.tap(find.text('Grant access'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      expect(find.byType(PermissionGuidePage), findsNothing);
      expect(repository.writes, isEmpty);
      expect(_switchOf(tester, 'Phone notifications').value, isFalse);
      expect(find.text('Needs Notification access'), findsOneWidget);
    });

    testWidgets('a permission revoked later keeps the switch, says why, and the module can still be switched off', (tester) async {
      final permissions = FakePermissionRepository({PermissionKind.notificationAccess: PermissionStatus.granted});
      registerFeatureRegistry(const [_phoneNotifications], repository, permissions);
      await _pumpSettings(tester);
      await tester.tap(find.byWidget(_switchOf(tester, 'Phone notifications')));
      await tester.pumpAndSettle();
      expect(find.text('Needs Notification access'), findsNothing);

      permissions.setStatus(PermissionKind.notificationAccess, PermissionStatus.blocked);
      await tester.pumpAndSettle();

      expect(_switchOf(tester, 'Phone notifications').value, isTrue);
      expect(find.text('Needs Notification access'), findsOneWidget);
      expect(find.text('0 of 1 on · off = no service, no page'), findsOneWidget);

      await tester.tap(find.byWidget(_switchOf(tester, 'Phone notifications')));
      await tester.pumpAndSettle();

      expect(repository.writes, [('phoneNotifications', true), ('phoneNotifications', false)]);
      expect(find.byType(PermissionGuidePage), findsNothing);
      expect(_switchOf(tester, 'Phone notifications').value, isFalse);
    });

    for (final screen in TestScreen.values) {
      for (final locale in GDLocalizations.supportedLocales) {
        testWidgets('its row lays out without overflow on ${screen.name} in ${locale.languageCode}', (tester) async {
          setTestScreen(tester, screen);
          _setPhoneLocales(tester, [locale]);
          registerFeatureRegistry(const [_phoneNotifications, ..._modules], repository, FakePermissionRepository.none());

          await _pumpSettings(tester);

          expect(tester.takeException(), isNull);
          expect(find.byType(OutlinedButton), findsOneWidget);
        });
      }
    }
  });

  testWidgets('the Settings quick action on Home opens Settings and the back item returns to Home', (tester) async {
    registerFeatureRegistry(_modules, repository);
    await tester.pumpWidget(const GHDeckApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(SettingsPage), findsNothing);
  });

  testWidgets('Settings opened directly goes to Home from the back item', (tester) async {
    registerFeatureRegistry(_modules, repository);
    await _pumpSettings(tester);

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
  });
}

Future<void> _pumpSettings(WidgetTester tester) async {
  await tester.pumpWidget(const GHDeckApp(initialLocation: GDRoutes.settings));
  await tester.pumpAndSettle();
}

Future<void> _openDisplay(WidgetTester tester) async {
  await tester.tap(find.byWidgetPredicate((widget) => widget is Text && (widget.data == 'Display' || widget.data == 'Hiển thị')).first);
  await tester.pumpAndSettle();
}

void _registerLauncher(_FakeKioskApi api) => getIt
  ..registerSingleton(LauncherPlatformDatasource(api))
  ..registerLazySingleton<LauncherRepository>(LauncherRepositoryImpl.new);

void _leaveAndResume(WidgetTester tester) => [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
].forEach(tester.binding.handleAppLifecycleStateChanged);

// The label of the language segment marked selected for screen readers.
String _selectedLanguage(WidgetTester tester) {
  final selected = find.byWidgetPredicate((widget) => widget is Semantics && (widget.properties.inMutuallyExclusiveGroup ?? false) && (widget.properties.selected ?? false));
  return tester.widget<Text>(find.descendant(of: selected, matching: find.byType(Text))).data!;
}

Switch _switchOf(WidgetTester tester, String moduleTitle) => tester.widget<Switch>(
  find.descendant(
    of: find.ancestor(of: find.text(moduleTitle), matching: find.byType(MergeSemantics)),
    matching: find.byType(Switch),
  ),
);

void _setPhoneLocales(WidgetTester tester, List<Locale> locales) {
  tester.platformDispatcher.localesTestValue = locales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

// Another app is the launcher until the test says otherwise; failure is thrown while there is one.
final class _FakeKioskApi extends KioskApi {
  PlatformException? failure;
  int checkCount = 0;
  int openCount = 0;
  bool isDefault = false;

  @override
  Future<bool> isDefaultLauncher() async {
    checkCount++;
    if (failure case final failure?) throw failure;
    return isDefault;
  }

  @override
  Future<void> openLauncherSettings() async {
    if (failure case final failure?) throw failure;
    openCount++;
  }
}

String _clockTitle(GDLocalizations strings) => 'Clock & weather';

String _pcLinkTitle(GDLocalizations strings) => strings.localeName == 'vi' ? 'Kết nối máy tính' : 'Computer link';

String _macroPadTitle(GDLocalizations strings) => 'Macro pad';

String _phoneNotificationsTitle(GDLocalizations strings) => 'Phone notifications';
