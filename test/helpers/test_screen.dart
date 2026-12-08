import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// Landscape screens every layout widget test runs on, in logical pixels.
enum TestScreen {
  smallPhone(Size(640.0, 320.0)),
  design(Size(800.0, 360.0)),
  tablet(Size(1180.0, 820.0));

  const TestScreen(this.size);

  final Size size;
}

void setTestScreen(WidgetTester tester, TestScreen screen) {
  tester.view
    ..devicePixelRatio = 1.0
    ..physicalSize = screen.size;
  addTearDown(tester.view.reset);
}
