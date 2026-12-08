import 'dart:math' as math;

import 'package:flutter/widgets.dart';

// Maps sizes drawn on the 800×360 dp design canvas to the real screen.
@immutable
final class GDLayout {
  factory GDLayout.fromSize(Size size) {
    final ratio = math.min(size.longestSide / designSize.width, size.shortestSide / designSize.height);
    return GDLayout._(GDLayoutBreakpoint.fromShortestSide(size.shortestSide), ratio.clamp(minScale, maxScale));
  }

  const GDLayout._(this.breakpoint, this.scale);

  final GDLayoutBreakpoint breakpoint;
  final double scale;

  static const Size designSize = Size(800.0, 360.0);
  // A bigger screen gets more room, not an ever larger clock.
  static const double maxScale = 1.5;
  static const double minScale = 0.8;

  // For display sizes only (clock, values, tile spacing); body and label text never shrink.
  double scaled(double designValue) => designValue * scale;
}

extension GDLayoutContext on BuildContext {
  GDLayout get gdLayout => GDLayout.fromSize(MediaQuery.sizeOf(this));
}

// Picked by the screen's shortest side, so it does not change with orientation.
enum GDLayoutBreakpoint {
  compact(0.0),
  regular(360.0),
  expanded(600.0);

  const GDLayoutBreakpoint(this.minShortestSide);

  final double minShortestSide;

  static GDLayoutBreakpoint fromShortestSide(double shortestSide) => values.lastWhere((breakpoint) => shortestSide >= breakpoint.minShortestSide, orElse: () => compact);
}
