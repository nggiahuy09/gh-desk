import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/define/theme/gd_theme.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/routes/router.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/home/presentation/views/home_page.dart';
import 'package:gh_deck/src/features/settings/presentation/views/settings_page.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_module_entity.dart';
import 'package:go_router/go_router.dart';

import '../../../../../helpers/fake_feature_registry.dart';
import '../../../../../helpers/test_screen.dart';

const _clock = FeatureModuleEntity(dependsOn: [], id: 'clock', enabledByDefault: true, title: _clockTitle);
const _pcLink = FeatureModuleEntity(dependsOn: [], id: 'pcLink', enabledByDefault: false, title: _pcLinkTitle);
const _macroPad = FeatureModuleEntity(dependsOn: ['pcLink'], id: 'macroPad', enabledByDefault: true, title: _macroPadTitle);
const List<FeatureModuleEntity> _modules = [_clock, _pcLink, _macroPad];

void main() {
  late FakeFeatureRegistryRepository repository;

  setUp(() => repository = FakeFeatureRegistryRepository());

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
    repository = FakeFeatureRegistryRepository(GDUnknownException(StateError('disk'), StackTrace.empty));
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

    repository.emitFailure(GDUnknownException(StateError('disk'), StackTrace.empty));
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

  testWidgets('the gear on Home opens Settings and the back item returns to Home', (tester) async {
    registerFeatureRegistry(_modules, repository);
    await tester.pumpWidget(const _App(initialLocation: GDRoutes.home));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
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
  await tester.pumpWidget(const _App(initialLocation: GDRoutes.settings));
  await tester.pumpAndSettle();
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

final class _App extends StatefulWidget {
  const _App({required this.initialLocation});

  final String initialLocation;

  @override
  State<_App> createState() => _AppState();
}

final class _AppState extends State<_App> {
  late final GoRouter _router = createRouter(widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    localizationsDelegates: GDLocalizations.localizationsDelegates,
    routerConfig: _router,
    supportedLocales: GDLocalizations.supportedLocales,
    theme: GDTheme.lock,
  );
}

String _clockTitle(GDLocalizations strings) => 'Clock & weather';

String _pcLinkTitle(GDLocalizations strings) => strings.localeName == 'vi' ? 'Kết nối máy tính' : 'Computer link';

String _macroPadTitle(GDLocalizations strings) => 'Macro pad';
