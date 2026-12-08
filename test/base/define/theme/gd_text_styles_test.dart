import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/define/theme/gd_dimens.dart';
import 'package:gh_deck/base/define/theme/gd_theme.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('text styles on the lock theme match the golden', (tester) async {
    await _pumpSpecimen(tester, GDTheme.lock);

    await expectLater(find.byType(_SpecimenView), matchesGoldenFile('goldens/gd_text_styles_lock.png'));
  });

  testWidgets('text styles on the settings theme match the golden', (tester) async {
    await _pumpSpecimen(tester, GDTheme.settings);

    await expectLater(find.byType(_SpecimenView), matchesGoldenFile('goldens/gd_text_styles_settings.png'));
  });

  testWidgets('serif number styles use tabular figures', (tester) async {
    await _pumpSpecimen(tester, GDTheme.lock);
    final styles = tester.element(find.byType(_SpecimenView)).gdTextStyles;

    expect(_width('1111', styles.value), _width('0000', styles.value));
    expect(_width('11:11', styles.clock), _width('00:00', styles.clock));
    // Proportional sans proves the real fonts are loaded, not the square test font.
    expect(_width('1111', styles.body), lessThan(_width('0000', styles.body)));
  });
}

// Font files load from assets asynchronously, outside the fake clock.
Future<void> _pumpSpecimen(WidgetTester tester, ThemeData theme) async {
  tester.view
    ..physicalSize = const Size(800.0, 560.0)
    ..devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, theme: theme, home: const _SpecimenView()));
  await tester.runAsync(GoogleFonts.pendingFonts);
  await tester.pump();
}

double _width(String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

final class _SpecimenView extends StatelessWidget {
  const _SpecimenView();

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final styles = context.gdTextStyles;
    return Material(
      color: colors.background,
      child: Padding(
        padding: const EdgeInsets.all(GDSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('09:41', style: styles.clock),
            Text('Đến giờ uống nước', style: styles.display),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '1,25', style: styles.value),
                  TextSpan(
                    text: ' L',
                    style: styles.mono.copyWith(color: colors.textTertiary),
                  ),
                ],
              ),
            ),
            Text('Modules · Mô-đun', style: styles.title),
            Text('Cấp quyền Truy cập thông báo để GH Deck đọc thông báo từ ứng dụng khác.', style: styles.body),
            Text('Battery · Updated 09:38', style: styles.label.copyWith(color: colors.textSecondary)),
            Text('cpu 23%  ram 11.2 / 16 GB  ttl 30m', style: styles.mono.copyWith(color: colors.textTertiary)),
            Row(
              children: [
                for (final color in [colors.ok, colors.warn, colors.error, colors.clay])
                  SizedBox.square(
                    dimension: GDSpacing.xl,
                    child: ColoredBox(color: color),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
