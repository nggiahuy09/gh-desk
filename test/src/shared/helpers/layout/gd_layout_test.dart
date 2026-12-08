import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/src/shared/helpers/layout/gd_layout.dart';

import '../../../../helpers/test_screen.dart';

void main() {
  group('GDLayout.fromSize', () {
    test('the design canvas size is scale 1 on the regular breakpoint', () {
      final layout = GDLayout.fromSize(GDLayout.designSize);

      expect(layout.scale, 1.0);
      expect(layout.breakpoint, GDLayoutBreakpoint.regular);
      expect(layout.scaled(112.0), 112.0);
    });

    test('scale follows the tighter side, so a wide screen does not overflow its height', () {
      expect(GDLayout.fromSize(const Size(1000.0, 360.0)).scale, 1.0);
      expect(GDLayout.fromSize(const Size(880.0, 396.0)).scale, closeTo(1.1, 1e-9));
    });

    test('scale is clamped to the min and max', () {
      expect(GDLayout.fromSize(const Size(480.0, 240.0)).scale, GDLayout.minScale);
      expect(GDLayout.fromSize(const Size(2000.0, 1500.0)).scale, GDLayout.maxScale);
      expect(GDLayout.fromSize(Size.zero).scale, GDLayout.minScale);
    });

    test('a portrait size gives the same layout as its landscape twin', () {
      final portrait = GDLayout.fromSize(const Size(360.0, 800.0));

      expect(portrait.scale, 1.0);
      expect(portrait.breakpoint, GDLayoutBreakpoint.regular);
    });
  });

  test('breakpoints switch at a shortest side of 360 and 600', () {
    expect(GDLayoutBreakpoint.fromShortestSide(0.0), GDLayoutBreakpoint.compact);
    expect(GDLayoutBreakpoint.fromShortestSide(359.9), GDLayoutBreakpoint.compact);
    expect(GDLayoutBreakpoint.fromShortestSide(360.0), GDLayoutBreakpoint.regular);
    expect(GDLayoutBreakpoint.fromShortestSide(599.9), GDLayoutBreakpoint.regular);
    expect(GDLayoutBreakpoint.fromShortestSide(600.0), GDLayoutBreakpoint.expanded);
    expect(GDLayoutBreakpoint.fromShortestSide(double.nan), GDLayoutBreakpoint.compact);
  });

  group('context.gdLayout', () {
    const expected = {
      TestScreen.smallPhone: (GDLayoutBreakpoint.compact, 0.8),
      TestScreen.design: (GDLayoutBreakpoint.regular, 1.0),
      TestScreen.tablet: (GDLayoutBreakpoint.expanded, 1.475),
    };

    for (final MapEntry(key: screen, value: (breakpoint, scale)) in expected.entries) {
      testWidgets('reads the screen size on ${screen.name}', (tester) async {
        setTestScreen(tester, screen);
        final layouts = <GDLayout>[];

        await tester.pumpWidget(_LayoutProbeWidget(onLayout: layouts.add));

        expect(layouts.single.breakpoint, breakpoint);
        expect(layouts.single.scale, closeTo(scale, 1e-9));
      });
    }

    testWidgets('rebuilds with the new layout when the screen size changes', (tester) async {
      setTestScreen(tester, TestScreen.design);
      final layouts = <GDLayout>[];
      await tester.pumpWidget(_LayoutProbeWidget(onLayout: layouts.add));

      setTestScreen(tester, TestScreen.tablet);
      await tester.pump();

      expect(layouts.map((l) => l.breakpoint), [GDLayoutBreakpoint.regular, GDLayoutBreakpoint.expanded]);
    });
  });
}

final class _LayoutProbeWidget extends StatelessWidget {
  const _LayoutProbeWidget({required void Function(GDLayout layout) onLayout}) : _onLayout = onLayout;

  final void Function(GDLayout layout) _onLayout;

  @override
  Widget build(BuildContext context) {
    _onLayout.call(context.gdLayout);
    return const SizedBox.shrink();
  }
}
