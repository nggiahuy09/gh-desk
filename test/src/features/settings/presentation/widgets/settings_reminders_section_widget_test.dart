import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/routes/router.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_active_hours.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_rule.dart';
import 'package:gh_deck/src/features/water/domain/entities/water_preferences_entity.dart';
import 'package:gh_deck/src/features/water/domain/repositories/water_repo.dart';

import '../../../../../helpers/app_fonts.dart';
import '../../../../../helpers/fake_battery_repo.dart';
import '../../../../../helpers/fake_clock_repo.dart';
import '../../../../../helpers/fake_feature_registry.dart';
import '../../../../../helpers/fake_locale_repo.dart';
import '../../../../../helpers/fake_reminder_repo.dart';
import '../../../../../helpers/fake_water_repo.dart';
import '../../../../../helpers/fake_weather_repo.dart';
import '../../../../../helpers/test_screen.dart';

final _failure = GDUnknownException(StateError('disk full'), StackTrace.empty);

void main() {
  late FakeReminderRepository reminders;

  setUp(() {
    reminders = FakeReminderRepository();
    registerLocaleRepository(FakeLocaleRepository());
    registerFeatureRegistry(const [], FakeFeatureRegistryRepository());
    registerClockRepository();
    registerReminderRepository(reminders);
    registerWeatherRepositories();
    registerBatteryRepository();
  });

  testWidgets('the water reminder also sets the daily goal and the glass size', (tester) async {
    await _openReminders(tester);
    expect(find.text('2.0 L'), findsOneWidget);

    await tester.tap(find.byTooltip('Increase goal'));
    await tester.pumpAndSettle();
    expect(find.text('2.1 L'), findsOneWidget);

    await tester.tap(find.text('500 ml'));
    await tester.pumpAndSettle();
    expect((await getIt.get<WaterRepository>().watchPreferences().first).toNullable(), const WaterPreferencesEntity(glassSize: WaterGlassSize.ml500, goalMl: 2100));

    await tester.tap(find.text('Bedtime'));
    await tester.pumpAndSettle();
    expect(find.text('Daily goal'), findsNothing);
  });

  testWidgets('water settings that cannot be read are locked', (tester) async {
    await _openReminders(tester, water: FakeWaterRepository(readFailure: _failure));

    expect(find.text('--'), findsOneWidget);
    expect(tester.widget<IconButton>(find.ancestor(of: find.byTooltip('Increase goal'), matching: find.byType(IconButton))).onPressed, isNull);
    expect(find.text('500 ml').hitTestable(), findsNothing);
  });

  testWidgets('a water setting that cannot be saved says so', (tester) async {
    await _openReminders(tester, water: FakeWaterRepository(saveFailure: _failure));

    await tester.tap(find.byTooltip('Decrease goal'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't save the water settings. Please try again."), findsOneWidget);
    expect(find.text('2.0 L'), findsOneWidget);
  });

  testWidgets('lists every reminder with its schedule, and shows the first one', (tester) async {
    await _openReminders(tester);

    expect(find.text('Water'), findsNWidgets(2));
    expect(find.text('Every 60 min'), findsOneWidget);
    expect(find.text('Eye break 20-20-20'), findsOneWidget);
    expect(find.text('Every 20 min'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    expect(find.text('Daily 23:30'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('22:00'), findsOneWidget);
  });

  testWidgets('a reminder is switched on, and its interval changed', (tester) async {
    await _openReminders(tester);
    await tester.tap(find.text('Stand up'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(reminders.reminderOf(ReminderType.standUp).isEnabled, isTrue);
    expect(find.text('Off'), findsNothing);

    await _pick(tester, from: '60 min', to: '45 min');
    expect(reminders.reminderOf(ReminderType.standUp).rule, IntervalReminderRule(45));
    expect(find.text('Every 45 min'), findsOneWidget);
  });

  testWidgets('active hours are changed on either side, switched off for all day, and back on', (tester) async {
    await _openReminders(tester);

    await _pick(tester, from: '08:00', to: '08:30');
    await _pick(tester, from: '22:00', to: '21:45');
    expect(reminders.reminderOf(ReminderType.water).activeHours, ReminderActiveHours(fromMinute: 8 * 60 + 30, toMinute: 21 * 60 + 45));

    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();
    expect(reminders.reminderOf(ReminderType.water).activeHours, isNull);
    expect(find.text('All day'), findsOneWidget);

    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();
    expect(reminders.reminderOf(ReminderType.water).activeHours, ReminderActiveHours(fromMinute: 8 * 60, toMinute: 22 * 60));
  });

  testWidgets("the menu opens at the current time and leaves out the other side's", (tester) async {
    await _openReminders(tester);

    await tester.tap(find.text('22:00'));
    await tester.pumpAndSettle();

    expect(find.descendant(of: find.byType(PopupMenuItem<int>), matching: find.text('22:00')).hitTestable(), findsOneWidget);
    expect(find.descendant(of: find.byType(PopupMenuItem<int>), matching: find.text('08:00')), findsNothing);
  });

  testWidgets('bedtime has a time of day and no active hours', (tester) async {
    await _openReminders(tester);
    await tester.tap(find.text('Bedtime'));
    await tester.pumpAndSettle();
    expect(find.text('Active hours'), findsNothing);

    await _pick(tester, from: '23:30', to: '23:00');

    expect(reminders.reminderOf(ReminderType.bedtime).rule, DailyReminderRule(23 * 60));
    expect(find.text('Daily 23:00'), findsOneWidget);
  });

  testWidgets('a failed save says so and keeps the switch', (tester) async {
    reminders.saveFailure = _failure;
    await _openReminders(tester);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    expect(find.text("Couldn't save the reminder. Please try again."), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
  });

  testWidgets('says when the reminders cannot be read', (tester) async {
    reminders.readFailure = _failure;
    await _openReminders(tester);

    expect(find.text("Couldn't read the reminders."), findsOneWidget);
    expect(find.byType(Switch), findsNothing);
  });

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      testWidgets('fits ${screen.name} in ${locale.languageCode} and matches the golden', (tester) async {
        setTestScreen(tester, screen);
        tester.platformDispatcher.localesTestValue = [locale];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await loadAppFonts(tester);

        await _openReminders(tester);

        expect(tester.takeException(), isNull);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/settings_reminders_${screen.name}_${locale.languageCode}.png'));
      });
    }
  }
}

Future<void> _openReminders(WidgetTester tester, {FakeWaterRepository? water}) async {
  registerWaterRepository(water);
  await tester.pumpWidget(const GHDeckApp(initialLocation: GDRoutes.settings));
  await tester.pumpAndSettle();
  await tester.tap(find.byWidgetPredicate((widget) => widget is Text && (widget.data == 'Reminders' || widget.data == 'Nhắc nhở')).first);
  await tester.pumpAndSettle();
}

// Opens the menu of the chip showing from, then picks to.
Future<void> _pick(WidgetTester tester, {required String from, required String to}) async {
  await tester.tap(find.text(from));
  await tester.pumpAndSettle();
  final option = find.descendant(of: find.byType(PopupMenuItem<int>), matching: find.text(to));
  await tester.ensureVisible(option);
  await tester.pumpAndSettle();
  await tester.tap(option);
  await tester.pumpAndSettle();
}
