import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/bootstrap/bootstrap.dart';
import 'package:logging/logging.dart';

import '../../helpers/log_capture.dart';

void main() {
  test('a framework error is logged as SEVERE with its context', () {
    final records = captureLogs();
    final stack = StackTrace.current;

    reportFlutterError(FlutterErrorDetails(exception: StateError('layout'), stack: stack, context: ErrorDescription('while laying out Home')));

    final record = records.single;
    expect(record.level, Level.SEVERE);
    expect(record.loggerName, 'Bootstrap');
    expect(record.message, 'Flutter error: Bad state: layout (while laying out Home)');
    expect(record.error, isA<StateError>());
    expect(record.stackTrace, stack);
  });

  test('a silent framework error is only a warning', () {
    final records = captureLogs();

    reportFlutterError(FlutterErrorDetails(exception: Exception('image 404'), silent: true));

    expect(records.single.level, Level.WARNING);
  });

  test('uncaught platform and zone errors are logged', () {
    final records = captureLogs();

    expect(reportPlatformError(StateError('platform'), StackTrace.current), isTrue);
    reportZoneError(StateError('zone'), StackTrace.current);

    expect(records.map((r) => r.message), ['Uncaught platform error', 'Uncaught zone error']);
    expect(records.every((r) => r.level == Level.SEVERE), isTrue);
  });

  testWidgets('with the handlers installed, a widget that throws in build is logged', (tester) async {
    final records = captureLogs();
    final previousFlutterOnError = FlutterError.onError;
    final previousPlatformOnError = PlatformDispatcher.instance.onError;

    installGlobalErrorHandlers();
    try {
      expect(FlutterError.onError, reportFlutterError);
      expect(PlatformDispatcher.instance.onError, reportPlatformError);
      await tester.pumpWidget(const _ThrowsInBuildWidget());
    } finally {
      // flutter_test fails if FlutterError.onError is still replaced after the body.
      FlutterError.onError = previousFlutterOnError;
      PlatformDispatcher.instance.onError = previousPlatformOnError;
    }

    final record = records.singleWhere((r) => r.level == Level.SEVERE);
    expect(record.message, startsWith('Flutter error: Bad state: broken widget'));
  });
}

final class _ThrowsInBuildWidget extends StatelessWidget {
  const _ThrowsInBuildWidget();

  @override
  Widget build(BuildContext context) => throw StateError('broken widget');
}
