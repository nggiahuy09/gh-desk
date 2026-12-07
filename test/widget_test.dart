import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/main.dart';

void main() {
  testWidgets('GhDeckApp boots and shows the placeholder', (tester) async {
    await tester.pumpWidget(const GhDeckApp());

    expect(find.text('GH Deck'), findsOneWidget);
  });
}
