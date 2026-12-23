import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/define/theme/gd_colors.dart';
import 'package:gh_deck/base/define/theme/gd_theme.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/presentation/blocs/reminder_card/reminder_card_bloc.dart';
import 'package:gh_deck/src/features/reminders/presentation/widgets/reminder_card_overlay_widget.dart';

import '../../../../../helpers/app_fonts.dart';
import '../../../../../helpers/fake_clock_repo.dart';
import '../../../../../helpers/fake_reminder_repo.dart';
import '../../../../../helpers/fake_water_repo.dart';
import '../../../../../helpers/test_screen.dart';

final _failure = GDUnknownException(StateError('locked'), StackTrace.empty);

void main() {
  late FakeReminderRepository reminders;
  late int tapsBehind;

  setUp(() {
    reminders = FakeReminderRepository();
    tapsBehind = 0;
    registerClockRepository();
    registerReminderRepository(reminders);
  });

  Future<void> pumpOverlay(WidgetTester tester, {Locale locale = const Locale('en'), FakeWaterRepository? water}) async {
    registerWaterRepository(water);
    await loadAppFonts(tester);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: GDLocalizations.localizationsDelegates,
        supportedLocales: GDLocalizations.supportedLocales,
        theme: GDTheme.lock,
        home: BlocProvider(
          create: (_) => ReminderCardBloc(),
          child: Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => tapsBehind++),
                const ReminderCardOverlayWidget(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('leaves the screen usable until a reminder fires, then covers it', (tester) async {
    await withClock(Clock.fixed(designNow), () async {
      await pumpOverlay(tester);
      await tester.tapAt(const Offset(5.0, 5.0));
      expect(tapsBehind, 1);

      reminders.fire(ReminderType.eyeBreak, designNow);
      await tester.pumpAndSettle();
      expect(find.text('Rest your eyes'), findsOneWidget);
      expect(find.text('09:41'), findsOneWidget);
      expect(find.text('Auto-dismisses after 2 min · logged as missed'), findsOneWidget);
      await tester.tapAt(const Offset(5.0, 5.0));
      expect(tapsBehind, 1);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(reminders.outcomes, {1: 'done'});
      expect(find.text('Rest your eyes'), findsNothing);
      await tester.tapAt(const Offset(5.0, 5.0));
      expect(tapsBehind, 2);
    });
  });

  testWidgets('the water card shows today and the last glass, and a glass answers it', (tester) async {
    await withClock(Clock.fixed(designNow), () async {
      final logId = reminders.fire(ReminderType.water, designNow);
      await pumpOverlay(tester);

      expect(find.text('1.25 of 2.0 L today · last glass 58m ago'), findsOneWidget);
      expect(_fillOf(tester, '+250 ml'), GDColors.lock.text);
      expect(find.text('Done'), findsNothing);

      await tester.tap(find.text('+500 ml'));
      await tester.pumpAndSettle();
      expect(reminders.outcomes, {logId: 'done'});
      expect(find.text('Time for water'), findsNothing);
    });
  });

  testWidgets('with no glass today the water card shows only the amount', (tester) async {
    await withClock(Clock.fixed(designNow), () async {
      reminders.fire(ReminderType.water, designNow);
      await pumpOverlay(tester, water: FakeWaterRepository(logs: const []));
      expect(find.text('0.00 of 2.0 L today'), findsOneWidget);
    });
  });

  testWidgets('water that cannot be read shows no amount and still takes a glass', (tester) async {
    await withClock(Clock.fixed(designNow), () async {
      final logId = reminders.fire(ReminderType.water, designNow);
      await pumpOverlay(tester, water: FakeWaterRepository(readFailure: _failure));
      expect(find.textContaining('today'), findsNothing);

      await tester.tap(find.text('+150 ml'));
      await tester.pumpAndSettle();
      expect(reminders.outcomes, {logId: 'done'});
    });
  });

  testWidgets('a custom reminder shows its own title; snooze and skip are logged', (tester) async {
    await withClock(Clock.fixed(designNow), () async {
      reminders
        ..fire(ReminderType.custom, designNow, title: 'Tưới cây')
        ..fire(ReminderType.standUp, designNow);
      await pumpOverlay(tester, locale: const Locale('vi'));
      expect(find.text('Tưới cây'), findsOneWidget);

      await tester.tap(find.text('Hoãn 10 phút'));
      await tester.pumpAndSettle();
      expect(find.text('Đến giờ đứng dậy'), findsOneWidget);

      await tester.tap(find.text('Bỏ qua'));
      await tester.pumpAndSettle();
      expect(reminders.outcomes, {1: 'snoozed', 2: 'skipped'});
    });
  });

  testWidgets('an answer that cannot be saved says so and keeps the card', (tester) async {
    await withClock(Clock.fixed(designNow), () async {
      reminders
        ..fire(ReminderType.bedtime, designNow)
        ..saveFailure = _failure;
      await pumpOverlay(tester);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Time for bed'), findsOneWidget);
      expect(find.text("Couldn't save your answer. Please try again."), findsOneWidget);
    });
  });

  testWidgets('large system text scrolls instead of overflowing', (tester) async {
    setTestScreen(tester, TestScreen.smallPhone);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await withClock(Clock.fixed(designNow), () async {
      reminders.fire(ReminderType.standUp, designNow);
      await pumpOverlay(tester);

      expect(tester.takeException(), isNull);
    });
  });

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      testWidgets('water fits ${screen.name} in ${locale.languageCode} and matches the golden', (tester) async {
        setTestScreen(tester, screen);
        await withClock(Clock.fixed(designNow), () async {
          reminders.fire(ReminderType.water, designNow);
          await pumpOverlay(tester, locale: locale);

          expect(tester.takeException(), isNull);
          expect(tester.getSize(find.bySubtype<ButtonStyleButton>().first).height, greaterThanOrEqualTo(44.0));
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/reminder_card_water_${screen.name}_${locale.languageCode}.png'));
        });
      });
    }
  }

  testWidgets('a reminder with a Done button matches the golden', (tester) async {
    setTestScreen(tester, TestScreen.design);
    await withClock(Clock.fixed(designNow), () async {
      reminders.fire(ReminderType.eyeBreak, designNow);
      await pumpOverlay(tester);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/reminder_card_eye_break_design_en.png'));
    });
  });
}

Color? _fillOf(WidgetTester tester, String label) =>
    tester.widget<ButtonStyleButton>(find.ancestor(of: find.text(label), matching: find.bySubtype<ButtonStyleButton>())).style?.backgroundColor?.resolve({});
