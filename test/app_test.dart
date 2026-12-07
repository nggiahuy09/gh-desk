import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/routes/router.dart';
import 'package:gh_deck/src/features/home/presentation/views/home_page.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('GHDeckApp boots on the home route', (tester) async {
    await tester.pumpWidget(const GHDeckApp());

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('GH Deck'), findsOneWidget);
    expect(GoRouter.of(tester.element(find.byType(HomePage))).state.matchedLocation, GDRoutes.home);
  });
}
