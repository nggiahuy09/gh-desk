import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/foreground/gd_foreground_task.dart';

const _channel = MethodChannel('flutter_foreground_task/methods');

final class _FakeJob implements GDForegroundJob {
  bool isStarted = false;

  @override
  void start(void Function(Object message) sendToUi) => isStarted = true;

  @override
  Future<void> stop() async {}
}

void main() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late List<String> calls;
  late _FakeJob job;

  setUp(() {
    calls = [];
    job = _FakeJob();
    messenger.setMockMethodCallHandler(_channel, (call) async {
      calls.add(call.method);
      return call.method == 'isRunningService' && !calls.contains('stopService');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  });

  test('a service Android starts by itself stops at once in a build that does not run it', () async {
    await GDForegroundTaskHandler([job]).onStart(DateTime(2026), TaskStarter.system);
    await pumpEventQueue();

    expect(job.isStarted, isFalse);
    expect(calls, contains('stopService'));
  });

  test('a service the app starts runs its jobs', () async {
    await GDForegroundTaskHandler([job]).onStart(DateTime(2026), TaskStarter.developer);
    await pumpEventQueue();

    expect(job.isStarted, isTrue);
    expect(calls, isEmpty);
  });
}
