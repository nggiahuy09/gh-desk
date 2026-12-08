import 'package:flutter/animation.dart';

abstract final class GDSpacing {
  static const double xs = 4.0;
  static const double s = 8.0;
  static const double m = 12.0;
  static const double l = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
}

abstract final class GDRadius {
  static const double control = 8.0;
  static const double tile = 14.0;
  static const double sheet = 20.0;
  static const double pill = 999.0;
}

abstract final class GDMotion {
  static const Curve curve = Curves.easeOut;
  static const Duration page = Duration(milliseconds: 200);
  static const Duration toggle = Duration(milliseconds: 120);
}
