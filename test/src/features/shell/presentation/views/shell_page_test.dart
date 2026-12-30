import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/home/presentation/views/home_page.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/shell/presentation/widgets/shell_page_indicator_widget.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_module_entity.dart';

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

const _notifications = FeatureModuleEntity(dependsOn: [], id: 'notifications', enabledByDefault: true, title: _title);
const _battery = FeatureModuleEntity(dependsOn: [], id: 'battery', enabledByDefault: true, title: _title);
const _claude = FeatureModuleEntity(dependsOn: [], id: 'claude', enabledByDefault: false, title: _title);
const _pcLink = FeatureModuleEntity(dependsOn: [], id: 'pcLink', enabledByDefault: false, title: _title);

const List<FeatureModuleEntity> _modules = [_notifications, _battery, _claude, _pcLink];

// Every module but battery has a page showing its id.
final Map<String, Widget Function(BuildContext context)> _pages = {
  for (final id in const ['notifications', 'claude', 'pcLink']) id: (_) => Center(child: Text('page:$id')),
};

void main() {
  late FakeClockRepository clock;
  late FakeReminderRepository reminders;
  late FakeFeatureRegistryRepository repository;

  setUp(() {
    repository = FakeFeatureRegistryRepository();
    registerLocaleRepository(FakeLocaleRepository());
    registerFeatureRegistry(_modules, repository, null, _pages);
    clock = FakeClockRepository();
    registerClockRepository(clock);
    reminders = FakeReminderRepository();
    registerHotspotRepository();
    registerNetworkRepository();
    registerReminderRepository(reminders);
    registerWaterRepository();
    registerWeatherRepositories();
    registerBatteryRepository();
  });

  testWidgets('Home comes first, then the page of each active module in registry order', (tester) async {
    await repository.setEnabled('pcLink', isEnabled: true);
    await _pumpShell(tester);

    expect(find.byType(HomePage), findsOneWidget);
    expect(_indicator(tester).pageCount, 3);
    expect(_indicator(tester).currentIndex, 0);

    await _swipeToNextPage(tester);
    expect(find.text('page:notifications'), findsOneWidget);
    expect(_indicator(tester).currentIndex, 1);

    await _swipeToNextPage(tester);
    expect(find.text('page:pcLink'), findsOneWidget);
    expect(_indicator(tester).currentIndex, 2);
  });

  testWidgets('Home keeps its clock while another page shows, so coming back never shows it loading', (tester) async {
    await _pumpShell(tester);
    await _swipeToNextPage(tester);
    expect(find.text('page:notifications'), findsOneWidget);

    clock.tick(DateTime(2026, 12, 8, 9, 42));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(100.0, 0.0));
    await tester.pump();

    expect(find.text('09:42'), findsOneWidget);
    expect(find.text('--:--'), findsNothing);
  });

  testWidgets('a fired reminder covers whichever page is open, and the pages swipe again once it is answered', (tester) async {
    await withClock(Clock.fixed(designNow), () async {
      await _pumpShell(tester);
      await _swipeToNextPage(tester);
      reminders.fire(ReminderType.eyeBreak, designNow);
      await tester.pumpAndSettle();
      expect(find.text('Rest your eyes'), findsOneWidget);

      await tester.flingFrom(const Offset(20.0, 20.0), const Offset(300.0, 0.0), 1000.0);
      await tester.pumpAndSettle();
      expect(_indicator(tester).currentIndex, 1);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await tester.flingFrom(const Offset(20.0, 20.0), const Offset(300.0, 0.0), 1000.0);
      await tester.pumpAndSettle();
      expect(_indicator(tester).currentIndex, 0);
    });
  });

  testWidgets('with no module page, Home shows alone without an indicator', (tester) async {
    await repository.setEnabled('notifications', isEnabled: false);
    await _pumpShell(tester);

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(ShellPageIndicatorWidget), findsNothing);
  });

  testWidgets('switching a module off takes its page away, and switching it on brings it back', (tester) async {
    await _pumpShell(tester);
    expect(_indicator(tester).pageCount, 2);

    await repository.setEnabled('notifications', isEnabled: false);
    await tester.pumpAndSettle();

    expect(find.byType(ShellPageIndicatorWidget), findsNothing);
    await _swipeToNextPage(tester);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('page:notifications'), findsNothing);

    await repository.setEnabled('notifications', isEnabled: true);
    await tester.pumpAndSettle();

    expect(_indicator(tester).pageCount, 2);
    await _swipeToNextPage(tester);
    expect(find.text('page:notifications'), findsOneWidget);
  });

  testWidgets('when the page showing goes away, Home shows', (tester) async {
    await _pumpShell(tester);
    await _swipeToNextPage(tester);
    expect(find.text('page:notifications'), findsOneWidget);

    await repository.setEnabled('notifications', isEnabled: false);
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('page:notifications'), findsNothing);
  });

  testWidgets('pages coming or going before the one showing keep it in view', (tester) async {
    await repository.setEnabled('pcLink', isEnabled: true);
    await _pumpShell(tester);
    await _swipeToNextPage(tester);
    await _swipeToNextPage(tester);
    expect(find.text('page:pcLink'), findsOneWidget);

    await repository.setEnabled('claude', isEnabled: true);
    await tester.pumpAndSettle();

    expect(find.text('page:pcLink'), findsOneWidget);
    expect(_indicator(tester).currentIndex, 3);

    await repository.setEnabled('notifications', isEnabled: false);
    await tester.pumpAndSettle();

    expect(find.text('page:pcLink'), findsOneWidget);
    expect(_indicator(tester).pageCount, 3);
    expect(_indicator(tester).currentIndex, 2);
  });

  testWidgets('a module without a page adds no page', (tester) async {
    await _pumpShell(tester);

    await repository.setEnabled('battery', isEnabled: false);
    await tester.pumpAndSettle();
    await repository.setEnabled('battery', isEnabled: true);
    await tester.pumpAndSettle();

    expect(_indicator(tester).pageCount, 2);
  });

  testWidgets('the indicator tells screen readers which page is open, in English and Vietnamese', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpShell(tester);
    await _swipeToNextPage(tester);
    expect(find.bySemanticsLabel('Page 2 of 2'), findsOneWidget);

    tester.platformDispatcher.localesTestValue = const [Locale('vi')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Trang 2 trên 2'), findsOneWidget);
    semantics.dispose();
  });

  for (final screen in TestScreen.values) {
    testWidgets('lays out without overflow on ${screen.name}', (tester) async {
      setTestScreen(tester, screen);
      await repository.setEnabled('claude', isEnabled: true);
      await repository.setEnabled('pcLink', isEnabled: true);

      await _pumpShell(tester);
      await _swipeToNextPage(tester);

      expect(tester.takeException(), isNull);
      expect(_indicator(tester).pageCount, 4);
      expect(find.text('page:notifications'), findsOneWidget);
    });
  }
}

ShellPageIndicatorWidget _indicator(WidgetTester tester) => tester.widget(find.byType(ShellPageIndicatorWidget));

Future<void> _pumpShell(WidgetTester tester) async {
  await tester.pumpWidget(const GHDeckApp());
  await tester.pumpAndSettle();
}

Future<void> _swipeToNextPage(WidgetTester tester) async {
  await tester.fling(find.byType(PageView), const Offset(-300.0, 0.0), 1000.0);
  await tester.pumpAndSettle();
}

String _title(GDLocalizations strings) => strings.appTitle;
