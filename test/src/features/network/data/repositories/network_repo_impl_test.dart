import 'dart:async';
import 'dart:ui';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/network_api.g.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/network/data/datasources/network_platform_datasrc.dart';
import 'package:gh_deck/src/features/network/data/repositories/network_repo_impl.dart';
import 'package:gh_deck/src/features/network/domain/entities/network_speed_entity.dart';

const _interval = Duration(seconds: 2);

void main() {
  // The poller listens for the app hiding and showing, which needs a binding.
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(getIt.reset);

  group('speed', () {
    test('is the bytes between two reads over the time between them, sent from the second read on', () {
      _runSpeed([_wifi(1000000, 500000)], (async, api, results) {
        expect(results, isEmpty);

        api.interfaces = [_wifi(3000000, 750000)];
        async.elapse(_interval);
        expect(results, [_speed(8000000, 1000000)]);
      });
    });

    test('uses the time Android reports, not the interval', () {
      _runSpeed([_wifi(0, 0)], (async, api, results) {
        api
          ..interfaces = [_wifi(1000000, 0)]
          ..extraMillis = 2000;
        async.elapse(_interval);
        expect(results, [_speed(2000000, 0)]);
      });
    });

    test('adds up the connected networks', () {
      _runSpeed([_wifi(0, 0), _mobile(0, 0)], (async, api, results) {
        api.interfaces = [_wifi(1000000, 250000), _mobile(500000, 250000)];
        async.elapse(_interval);
        expect(results, [_speed(6000000, 2000000)]);
      });
    });

    test('a network that connects or drops brings no jump with its bytes since boot', () {
      _runSpeed([_wifi(900000000, 900000000)], (async, api, results) {
        api.interfaces = [_mobile(700000000, 700000000)];
        async.elapse(_interval);
        expect(results, [_speed(0, 0)]);

        api.interfaces = [_mobile(700250000, 700000000)];
        async.elapse(_interval);
        expect(results.last, _speed(1000000, 0));
      });
    });

    test('a count that starts again gives no speed, and the next read measures from it', () {
      _runSpeed([_wifi(900000000, 1000)], (async, api, results) {
        api.interfaces = [_wifi(5000, 251000)];
        async.elapse(_interval);
        expect(results, isEmpty);

        api.interfaces = [_wifi(255000, 251000)];
        async.elapse(_interval);
        expect(results, [_speed(1000000, 0)]);
      });
    });

    // Android 11 and older only give these two sums.
    test('bytes that move between the mobile and other sums are not traffic', () {
      _runSpeed([_sum('mobile', 500000000), _sum('other', 100000000)], (async, api, results) {
        api.interfaces = [_sum('mobile', 0), _sum('other', 600250000)];
        async.elapse(_interval);
        expect(results, [_speed(1000000, 0)]);

        api.interfaces = [_sum('mobile', 500500000), _sum('other', 100250000)];
        async.elapse(_interval);
        expect(results.last, _speed(2000000, 0));
      });
    });

    test('is 0 with no network, and an unchanged speed is sent once', () {
      _runSpeed([], (async, _, results) {
        async.elapse(_interval * 5);
        expect(results, [_speed(0, 0)]);
      });
    });

    test('a failed read is a Left, and the same speed is sent again after it', () {
      _runSpeed([], (async, api, results) {
        async.elapse(_interval);
        final failure = PlatformException(code: 'channel-error');
        api.failure = failure;
        async.elapse(_interval);
        expect(results.last.getLeft().toNullable()?.error, failure);

        api.failure = null;
        async.elapse(_interval);
        expect(results, hasLength(3));
        expect(results.last, _speed(0, 0));
      });
    });

    test('a read too soon after the last one, from a quick hide and show, is left out', () {
      _runSpeed([_wifi(0, 0)], (async, api, results) {
        api.interfaces = [_wifi(2000000, 0)];
        async.elapse(_interval);

        const [AppLifecycleState.inactive, AppLifecycleState.hidden].forEach(binding.handleAppLifecycleStateChanged);
        async.elapse(const Duration(milliseconds: 400));
        const [AppLifecycleState.inactive, AppLifecycleState.resumed].forEach(binding.handleAppLifecycleStateChanged);
        async.flushMicrotasks();
        expect(api.readCount, 3);
        expect(results, [_speed(8000000, 0)]);

        // 1.2 MB over the 2.4 s since the last read that counted.
        api.interfaces = [_wifi(3200000, 0)];
        async.elapse(_interval);
        expect(results, [_speed(8000000, 0), _speed(4000000, 0)]);
      });
    });

    test('starts again when the app comes back, without averaging over the time it was hidden', () {
      _runSpeed([_wifi(0, 0)], (async, api, results) {
        const [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused].forEach(binding.handleAppLifecycleStateChanged);
        async.elapse(const Duration(minutes: 5));
        expect(api.readCount, 1);

        api.interfaces = [_wifi(600000000, 0)];
        const [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed].forEach(binding.handleAppLifecycleStateChanged);
        async.flushMicrotasks();
        expect(api.readCount, 2);
        expect(results, isEmpty);

        api.interfaces = [_wifi(600250000, 0)];
        async.elapse(_interval);
        expect(results, [_speed(1000000, 0)]);
      });
    });
  });

  group('mobile data', () {
    test('is download and upload together, asked for the range given', () async {
      final api = _FakeNetworkApi()..usage = PlatformDataUsage(rxBytes: 1200, txBytes: 300);
      final (from, to) = (DateTime(2026, 12, 8), DateTime(2026, 12, 9));

      expect(await _repositoryWith(api).readMobileBytes(from: from, to: to), const Right<GDException, int>(1500));
      expect(api.usageRanges, [(from.millisecondsSinceEpoch, to.millisecondsSinceEpoch)]);
    });

    test('tells missing usage access apart from any other failure', () async {
      final (from, to) = (DateTime(2026, 12, 8), DateTime(2026, 12, 9));
      final api = _FakeNetworkApi()..failure = PlatformException(code: 'usageAccessDenied');
      final repository = _repositoryWith(api);
      expect((await repository.readMobileBytes(from: from, to: to)).getLeft().toNullable(), isA<GDUsageAccessException>());

      api.failure = PlatformException(code: 'unavailable');
      expect((await repository.readMobileBytes(from: from, to: to)).getLeft().toNullable(), isA<GDUnknownException>());
    });
  });
}

PlatformInterfaceCounters _wifi(int rxBytes, int txBytes) => PlatformInterfaceCounters(name: 'wlan0', rxBytes: rxBytes, txBytes: txBytes, isMobile: false);

PlatformInterfaceCounters _mobile(int rxBytes, int txBytes) => PlatformInterfaceCounters(name: 'rmnet0', rxBytes: rxBytes, txBytes: txBytes, isMobile: true);

PlatformInterfaceCounters _sum(String name, int rxBytes) => PlatformInterfaceCounters(name: name, rxBytes: rxBytes, txBytes: 0, isMobile: name == 'mobile');

Either<GDException, NetworkSpeedEntity> _speed(int down, int up) => Right(NetworkSpeedEntity(downBitsPerSecond: down, upBitsPerSecond: up));

NetworkRepositoryImpl _repositoryWith(_FakeNetworkApi api) {
  getIt.registerSingleton(NetworkPlatformDatasource(api));
  return NetworkRepositoryImpl();
}

// Watches the speed in fake time, with the first read done; the subscription is cancelled after the body.
void _runSpeed(
  List<PlatformInterfaceCounters> interfaces,
  void Function(FakeAsync async, _FakeNetworkApi api, List<Either<GDException, NetworkSpeedEntity>> results) body,
) {
  fakeAsync((async) {
    final api = _FakeNetworkApi(() => async.elapsed)..interfaces = interfaces;
    final results = <Either<GDException, NetworkSpeedEntity>>[];
    final subscription = _repositoryWith(api).watchSpeed().listen(results.add);
    async.flushMicrotasks();
    body.call(async, api, results);
    unawaited(subscription.cancel());
    async.flushMicrotasks();
    expect(async.pendingTimers, isEmpty);
  });
}

// Answers with what the test set, or throws failure while there is one; no platform channel.
final class _FakeNetworkApi extends NetworkApi {
  _FakeNetworkApi([this._elapsed]);

  final Duration Function()? _elapsed;

  List<PlatformInterfaceCounters> interfaces = [];
  PlatformException? failure;
  PlatformDataUsage usage = PlatformDataUsage(rxBytes: 0, txBytes: 0);
  int extraMillis = 0;

  final usageRanges = <(int from, int to)>[];
  int readCount = 0;

  @override
  Future<PlatformTrafficCounters> readCounters() async {
    readCount++;
    if (failure case final failure?) throw failure;
    return PlatformTrafficCounters(interfaces: interfaces, elapsedMillis: (_elapsed?.call().inMilliseconds ?? 0) + extraMillis);
  }

  @override
  Future<PlatformDataUsage> readMobileUsage(int fromMillis, int toMillis) async {
    usageRanges.add((fromMillis, toMillis));
    if (failure case final failure?) throw failure;
    return usage;
  }
}
