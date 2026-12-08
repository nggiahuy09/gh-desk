import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/display/gd_display_service.dart';
import 'package:logging/logging.dart';

import '../../../helpers/log_capture.dart';

const _landscapeCall = 'SystemChrome.setPreferredOrientations';
const _immersiveCall = 'SystemChrome.setEnabledSystemUIMode';

void main() {
  late List<MethodCall> systemCalls;
  late int keepScreenOnCalls;
  late GDDisplayService service;
  late PlatformException? systemFailure;
  late PlatformException? keepScreenOnFailure;

  setUp(() {
    systemCalls = [];
    keepScreenOnCalls = 0;
    systemFailure = null;
    keepScreenOnFailure = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (!call.method.startsWith('SystemChrome.')) return null;
      systemCalls.add(call);
      final failure = systemFailure;
      if (failure != null && call.method == _landscapeCall) throw failure;
      return null;
    });
    service = GDDisplayService(() async {
      keepScreenOnCalls++;
      final failure = keepScreenOnFailure;
      if (failure != null) throw failure;
    });
    addTearDown(() {
      service.dispose();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });
  });

  testWidgets('start locks landscape, hides the system bars and keeps the screen on', (tester) async {
    await service.start();

    expect(systemCalls.map((c) => c.method), [_landscapeCall, _immersiveCall]);
    expect(systemCalls.first.arguments, ['DeviceOrientation.landscapeLeft', 'DeviceOrientation.landscapeRight']);
    expect(systemCalls.last.arguments, 'SystemUiMode.immersiveSticky');
    expect(keepScreenOnCalls, 1);
  });

  testWidgets('coming back to the foreground applies the display mode again, once per resume', (tester) async {
    await service.start();
    await service.start();
    systemCalls.clear();
    keepScreenOnCalls = 0;

    _backgroundThenResume(tester);
    await tester.pump();

    expect(systemCalls.map((c) => c.method), [_landscapeCall, _immersiveCall]);
    expect(keepScreenOnCalls, 1);
  });

  testWidgets('after dispose a resume changes nothing', (tester) async {
    await service.start();
    service.dispose();
    systemCalls.clear();
    keepScreenOnCalls = 0;

    _backgroundThenResume(tester);
    await tester.pump();

    expect(systemCalls, isEmpty);
    expect(keepScreenOnCalls, 0);
  });

  testWidgets('a failing step is logged and the other steps still run', (tester) async {
    final records = captureLogs();
    systemFailure = PlatformException(code: 'orientation');
    keepScreenOnFailure = PlatformException(code: 'no-activity');

    await service.start();

    expect(systemCalls.map((c) => c.method), [_landscapeCall, _immersiveCall]);
    expect(keepScreenOnCalls, 1);
    final failures = records.where((r) => r.level == Level.SEVERE).toList();
    expect(failures.map((r) => r.message), ['Could not lock landscape', 'Could not keep screen on']);
    expect(failures.map((r) => (r.error! as PlatformException).code), ['orientation', 'no-activity']);
    expect(records.last.message, 'Display service started');
  });
}

// AppLifecycleListener only fires onResume after a valid inactive → resumed transition.
const List<AppLifecycleState> _backgroundThenResumeStates = [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
];

void _backgroundThenResume(WidgetTester tester) => _backgroundThenResumeStates.forEach(tester.binding.handleAppLifecycleStateChanged);
