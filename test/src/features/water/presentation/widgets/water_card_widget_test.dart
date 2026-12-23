import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/define/theme/gd_colors.dart';
import 'package:gh_deck/base/define/theme/gd_theme.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/water/domain/entities/water_preferences_entity.dart';
import 'package:gh_deck/src/features/water/presentation/blocs/water_bloc.dart';
import 'package:gh_deck/src/features/water/presentation/widgets/water_card_widget.dart';

import '../../../../../helpers/app_fonts.dart';
import '../../../../../helpers/fake_clock_repo.dart';
import '../../../../../helpers/fake_water_repo.dart';
import '../../../../../helpers/test_screen.dart';

final _failure = GDUnknownException(StateError('disk full'), StackTrace.empty);

void main() {
  setUp(registerClockRepository);

  testWidgets("shows today's share of the goal, and the glass picked in Settings stands out", (tester) async {
    await _pumpCard(tester, const Locale('en'), FakeWaterRepository(preferences: const WaterPreferencesEntity(glassSize: WaterGlassSize.ml500)));

    expect(find.text('62%'), findsOneWidget);
    expect(find.text('1.25 of 2.0 L · 2 of 4 glasses'), findsOneWidget);
    expect(_fillOf(tester, '+500 ml'), GDColors.lock.text);
    expect(_fillOf(tester, '+250 ml'), isNull);
  });

  testWidgets('with nothing logged today there is nothing to undo', (tester) async {
    await _pumpCard(tester, const Locale('en'), FakeWaterRepository(logs: const []));

    expect(find.text('0%'), findsOneWidget);
    expect(_button(tester, 'Undo').onPressed, isNull);
  });

  testWidgets('a glass that cannot be saved says so and keeps the amount, until one is saved', (tester) async {
    final water = FakeWaterRepository(saveFailure: _failure);
    await _pumpCard(tester, const Locale('en'), water);

    await tester.tap(find.text('+250 ml'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't save the change. Please try again."), findsOneWidget);
    expect(find.text('62%'), findsOneWidget);

    water.recoverSaves();
    await tester.tap(find.text('+250 ml'));
    await tester.pumpAndSettle();
    expect(find.text('1.50 of 2.0 L · 6 of 8 glasses'), findsOneWidget);
    expect(find.text("Couldn't save the change. Please try again."), findsNothing);
  });

  testWidgets('says when the water cannot be read', (tester) async {
    await _pumpCard(tester, const Locale('vi'), FakeWaterRepository(readFailure: _failure));

    expect(find.text('Chưa đọc được lượng nước hôm nay. Ứng dụng sẽ tự thử lại.'), findsOneWidget);
    expect(_button(tester, 'Hoàn tác').onPressed, isNull);
  });

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      testWidgets('fits ${screen.name} in ${locale.languageCode} and matches the golden', (tester) async {
        setTestScreen(tester, screen);

        await _pumpCard(tester, locale, FakeWaterRepository());

        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.bySubtype<ButtonStyleButton>().first).height, greaterThanOrEqualTo(44.0));
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/water_card_${screen.name}_${locale.languageCode}.png'));
      });
    }
  }
}

ButtonStyleButton _button(WidgetTester tester, String label) => tester.widget(find.ancestor(of: find.text(label), matching: find.bySubtype<ButtonStyleButton>()));

Color? _fillOf(WidgetTester tester, String label) => _button(tester, label).style?.backgroundColor?.resolve({});

Future<void> _pumpCard(WidgetTester tester, Locale locale, FakeWaterRepository water) => withClock(Clock.fixed(designNow), () async {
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
        create: (_) => WaterBloc(),
        child: Builder(
          builder: (context) => Scaffold(
            body: TextButton(onPressed: () => WaterCardWidget.show(context), child: const SizedBox()),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byType(TextButton));
  await tester.pumpAndSettle();
});
