import 'dart:async';
import 'dart:ui';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/hotspot_api.g.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/hotspot/data/datasources/hotspot_platform_datasrc.dart';
import 'package:gh_deck/src/features/hotspot/data/repositories/hotspot_repo_impl.dart';

const _interval = Duration(seconds: 3);

// Every code in pigeons/hotspot_api.dart, and one the app does not know.
final Map<String, TypeMatcher<GDException>> _failureByCode = {
  'accessDenied': isA<GDHotspotAccessException>(),
  'busy': isA<GDHotspotNotChangedException>(),
  'notChanged': isA<GDHotspotNotChangedException>(),
  'pageTimeout': isA<GDHotspotNotChangedException>(),
  'phoneLocked': isA<GDHotspotPhoneLockedException>(),
  'serviceNotRunning': isA<GDHotspotNotChangedException>(),
  'stateUnknown': isA<GDHotspotNotChangedException>(),
  'switchLocked': isA<GDHotspotSwitchLockedException>(),
  'unavailable': isA<GDHotspotUnavailableException>(),
  'channel-error': isA<GDUnknownException>(),
};

void main() {
  // The poller listens for the app hiding and showing, which needs a binding.
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(getIt.reset);

  test('reads the state at once and then every 3 s, and a failed read does not end it', () {
    fakeAsync((async) {
      final api = _FakeHotspotApi();
      final results = <Either<GDException, bool>>[];
      final subscription = _repositoryWith(api).watchEnabled().listen(results.add);
      async.flushMicrotasks();
      expect(results, [const Right<GDException, bool>(false)]);

      api.isOn = true;
      async.elapse(_interval);
      expect(results.last, const Right<GDException, bool>(true));

      api.failure = PlatformException(code: 'stateUnknown');
      async.elapse(_interval);
      expect(results.last.isLeft(), isTrue);

      api.failure = null;
      async.elapse(_interval);
      expect(results, hasLength(4));
      expect(results.last, const Right<GDException, bool>(true));

      unawaited(subscription.cancel());
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('a switch made while the app was hidden is seen as soon as it shows', () {
    fakeAsync((async) {
      final api = _FakeHotspotApi();
      final results = <Either<GDException, bool>>[];
      final subscription = _repositoryWith(api).watchEnabled().listen(results.add);
      async.flushMicrotasks();

      binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      api.isOn = true;
      async.elapse(_interval * 3);
      expect(results, hasLength(1));

      binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      async.flushMicrotasks();
      expect(results.last, const Right<GDException, bool>(true));

      unawaited(subscription.cancel());
      async.flushMicrotasks();
    });
  });

  test('switches on and off through the matching call', () async {
    final api = _FakeHotspotApi();
    final repository = _repositoryWith(api);

    expect((await repository.setEnabled(isEnabled: true)).isRight(), isTrue);
    expect(api.isOn, isTrue);
    expect((await repository.setEnabled(isEnabled: false)).isRight(), isTrue);
    expect(api.isOn, isFalse);
  });

  test('each code of a refused switch becomes its own failure', () async {
    final api = _FakeHotspotApi();
    final repository = _repositoryWith(api);

    for (final MapEntry(key: code, value: matcher) in _failureByCode.entries) {
      api.failure = PlatformException(code: code);
      expect((await repository.setEnabled(isEnabled: true)).getLeft().toNullable(), matcher, reason: code);
    }
  });

  test('a switch whose reply never comes fails in the end', () {
    fakeAsync((async) {
      Either<GDException, void>? result;
      unawaited(_repositoryWith(_FakeHotspotApi()..isStuck = true).setEnabled(isEnabled: true).then((value) => result = value));

      async.elapse(const Duration(seconds: 39));
      expect(result, isNull);
      async.elapse(const Duration(seconds: 1));
      expect(result?.getLeft().toNullable(), isA<GDUnknownException>());
    });
  });
}

HotspotRepositoryImpl _repositoryWith(_FakeHotspotApi api) {
  getIt.registerSingleton(HotspotPlatformDatasource(api));
  return HotspotRepositoryImpl();
}

// A hotspot in memory, or failure thrown while there is one; no platform channel.
final class _FakeHotspotApi extends HotspotApi {
  PlatformException? failure;
  bool isOn = false;
  bool isStuck = false;

  @override
  Future<bool> isEnabled() async {
    if (failure case final failure?) throw failure;
    return isOn;
  }

  @override
  Future<void> turnOff() => _switchTo(isEnabled: false);

  @override
  Future<void> turnOn() => _switchTo(isEnabled: true);

  Future<void> _switchTo({required bool isEnabled}) async {
    if (isStuck) return Completer<void>().future;
    if (failure case final failure?) throw failure;
    isOn = isEnabled;
  }
}
