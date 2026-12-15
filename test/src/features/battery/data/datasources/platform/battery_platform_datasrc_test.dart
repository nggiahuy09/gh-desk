import 'dart:async';
import 'dart:ui';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/battery_api.g.dart';
import 'package:gh_deck/src/features/battery/data/datasources/platform/battery_platform_datasrc.dart';

import '../../../../../../helpers/fake_battery_api.dart';

const _interval = Duration(seconds: 10);
final _failure = PlatformException(code: 'channel-error');

void main() {
  // The poller listens for the app hiding and resuming, which needs a binding.
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  // A test that leaves the app hidden would otherwise start the next one hidden.
  tearDown(() {
    if (binding.lifecycleState == AppLifecycleState.paused) _showApp(binding);
  });

  test('reads at once, then again after each interval', () {
    _runPoller((async, api, snapshots, errors, _) {
      expect(snapshots, hasLength(1));

      async.elapse(_interval - const Duration(milliseconds: 1));
      expect(api.readCount, 1);

      async.elapse(const Duration(milliseconds: 1));
      expect(api.readCount, 2);
      expect(snapshots, hasLength(2));
    });
  });

  test('asks for the next interval with the snapshot just read', () {
    fakeAsync((async) {
      final api = FakeBatteryApi(batterySnapshot(status: PlatformBatteryStatus.charging));
      final asked = <PlatformBatteryStatus?>[];
      final subscription = BatteryPlatformDatasource(api)
          .watch((snapshot) {
            asked.add(snapshot?.status);
            return _interval;
          })
          .listen((_) {});
      async.flushMicrotasks();
      api.answer(batterySnapshot());
      async.elapse(_interval);

      expect(asked, [PlatformBatteryStatus.charging, PlatformBatteryStatus.discharging]);
      unawaited(subscription.cancel());
      async.flushMicrotasks();
    });
  });

  test('a failed read arrives as an error, asks for the interval with null and reads again', () {
    fakeAsync((async) {
      final api = FakeBatteryApi()..fail(_failure);
      final asked = <PlatformBatterySnapshot?>[];
      final snapshots = <PlatformBatterySnapshot>[];
      final errors = <Object>[];
      final subscription = BatteryPlatformDatasource(api)
          .watch((snapshot) {
            asked.add(snapshot);
            return _interval;
          })
          .listen(snapshots.add, onError: errors.add);
      async.flushMicrotasks();
      expect(errors, [_failure]);
      expect(asked, [null]);

      api.answer(batterySnapshot());
      async.elapse(_interval);
      expect(snapshots, [batterySnapshot()]);

      unawaited(subscription.cancel());
      async.flushMicrotasks();
    });
  });

  test('stops while the app is hidden and reads at once when it comes back', () {
    _runPoller((async, api, _, _, _) {
      _hideApp(binding);
      async.elapse(const Duration(minutes: 5));
      expect(api.readCount, 1);
      expect(async.pendingTimers, isEmpty);

      _showApp(binding);
      async.flushMicrotasks();
      expect(api.readCount, 2);

      async.elapse(_interval);
      expect(api.readCount, 3);
      expect(async.pendingTimers, hasLength(1));
    });
  });

  test('a read still under way when the app hides is dropped', () {
    _runPoller((async, api, snapshots, _, _) {
      api.hold();
      async.elapse(_interval);
      _hideApp(binding);
      api.release();
      async.flushMicrotasks();

      expect(snapshots, hasLength(1));
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('a pause stops reading; a resume reads at once', () {
    _runPoller((async, api, _, _, subscription) {
      subscription.pause();
      async.elapse(const Duration(minutes: 5));
      expect(api.readCount, 1);
      expect(async.pendingTimers, isEmpty);

      subscription.resume();
      async.flushMicrotasks();
      expect(api.readCount, 2);
    });
  });

  test('an app resume while the listener is paused reads nothing', () {
    _runPoller((async, api, _, _, subscription) {
      subscription.pause();
      _hideApp(binding);
      _showApp(binding);
      async.flushMicrotasks();
      expect(api.readCount, 1);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('shown again without focus (split screen) reads at once', () {
    _runPoller((async, api, _, _, _) {
      _hideApp(binding);
      const [AppLifecycleState.hidden, AppLifecycleState.inactive].forEach(binding.handleAppLifecycleStateChanged);
      async.flushMicrotasks();
      expect(api.readCount, 2);

      async.elapse(_interval);
      expect(api.readCount, 3);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });
  });

  test('listened to while the app is hidden, it reads nothing until the app shows', () {
    _hideApp(binding);
    fakeAsync((async) {
      final api = FakeBatteryApi();
      final subscription = BatteryPlatformDatasource(api).watch((_) => _interval).listen((_) {});
      async.elapse(const Duration(minutes: 1));
      expect(api.readCount, 0);
      expect(async.pendingTimers, isEmpty);

      _showApp(binding);
      async.flushMicrotasks();
      expect(api.readCount, 1);

      unawaited(subscription.cancel());
      async.flushMicrotasks();
    });
  });

  test('a read taking over 5 seconds arrives as an error and reading goes on', () {
    _runPoller((async, api, snapshots, errors, _) {
      api.hold();
      async.elapse(_interval + const Duration(seconds: 5));
      expect(errors, [isA<TimeoutException>()]);

      api.release();
      async.elapse(_interval);
      expect(api.readCount, 3);
      expect(snapshots, hasLength(2));
    });
  });

  test('leaves no timer and ignores the app once the listener is gone', () {
    fakeAsync((async) {
      final api = FakeBatteryApi();
      unawaited(BatteryPlatformDatasource(api).watch((_) => _interval).listen((_) {}).cancel());
      async.flushMicrotasks();

      _hideApp(binding);
      _showApp(binding);
      async.elapse(const Duration(minutes: 1));
      expect(async.pendingTimers, isEmpty);
      expect(api.readCount, 1);
    });
  });
}

// Polls a FakeBatteryApi every _interval in fake time; the subscription is cancelled after the body.
void _runPoller(
  void Function(
    FakeAsync async,
    FakeBatteryApi api,
    List<PlatformBatterySnapshot> snapshots,
    List<Object> errors,
    StreamSubscription<PlatformBatterySnapshot> subscription,
  )
  body,
) {
  fakeAsync((async) {
    final api = FakeBatteryApi();
    final snapshots = <PlatformBatterySnapshot>[];
    final errors = <Object>[];
    final subscription = BatteryPlatformDatasource(api).watch((_) => _interval).listen(snapshots.add, onError: errors.add);
    async.flushMicrotasks();
    body.call(async, api, snapshots, errors, subscription);
    unawaited(subscription.cancel());
    async.flushMicrotasks();
  });
}

void _hideApp(TestWidgetsFlutterBinding binding) {
  const [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused].forEach(binding.handleAppLifecycleStateChanged);
}

void _showApp(TestWidgetsFlutterBinding binding) {
  const [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed].forEach(binding.handleAppLifecycleStateChanged);
}
