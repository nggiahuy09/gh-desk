import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/routes/router.dart';
import 'package:gh_deck/src/features/home/presentation/views/home_page.dart';
import 'package:go_router/go_router.dart';

const _taglineEn = 'Turns an old phone into a desk display.';
const _taglineVi = 'Biến điện thoại cũ thành màn hình phụ trên bàn.';

void main() {
  testWidgets('GHDeckApp boots on the home route', (tester) async {
    await tester.pumpWidget(const GHDeckApp());

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('GH Deck'), findsOneWidget);
    expect(GoRouter.of(tester.element(find.byType(HomePage))).state.matchedLocation, GDRoutes.home);
  });

  testWidgets('a phone set to Vietnamese shows the app in Vietnamese', (tester) async {
    _setPhoneLocales(tester, const [Locale('vi', 'VN')]);

    await tester.pumpWidget(const GHDeckApp());

    expect(find.text(_taglineVi), findsOneWidget);
    expect(Localizations.localeOf(tester.element(find.byType(HomePage))), const Locale('vi'));
  });

  testWidgets('a phone set to English shows the app in English', (tester) async {
    _setPhoneLocales(tester, const [Locale('en', 'GB')]);

    await tester.pumpWidget(const GHDeckApp());

    expect(find.text(_taglineEn), findsOneWidget);
    expect(Localizations.localeOf(tester.element(find.byType(HomePage))), const Locale('en'));
  });

  testWidgets('a phone language the app does not support falls back to English', (tester) async {
    _setPhoneLocales(tester, const [Locale('fr', 'FR')]);

    await tester.pumpWidget(const GHDeckApp());

    expect(find.text(_taglineEn), findsOneWidget);
  });

  testWidgets('Vietnamese is picked when it is the first supported language in the phone list', (tester) async {
    _setPhoneLocales(tester, const [Locale('fr', 'FR'), Locale('vi', 'VN'), Locale('en', 'US')]);

    await tester.pumpWidget(const GHDeckApp());

    expect(find.text(_taglineVi), findsOneWidget);
  });
}

void _setPhoneLocales(WidgetTester tester, List<Locale> locales) {
  tester.platformDispatcher.localesTestValue = locales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}
