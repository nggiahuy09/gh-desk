import 'dart:async';
import 'dart:ui';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/src/features/clock/data/datasources/clock_ticker_datasrc.dart';

const _minute = Duration(minutes: 1);
const _second = Duration(seconds: 1);
const _ticker = ClockTickerDatasource();

void main() {
  // The ticker listens for app resumes, which needs a binding.
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test('sends the current minute at once, cut down to the minute', () {
    _runTicker(DateTime(2026, 12, 8, 9, 41, 30, 250), _minute, (_, ticks, _) => expect(ticks, [DateTime(2026, 12, 8, 9, 41)]));
  });

  test('ticks exactly on the next minute, not before', () {
    _runTicker(DateTime(2026, 12, 8, 9, 41, 30), _minute, (async, ticks, _) {
      async.elapse(const Duration(seconds: 29, milliseconds: 999));
      expect(ticks, [DateTime(2026, 12, 8, 9, 41)]);

      async.elapse(const Duration(milliseconds: 1));
      expect(ticks, [DateTime(2026, 12, 8, 9, 41), DateTime(2026, 12, 8, 9, 42)]);
    });
  });

  test('crosses the hour and midnight into the next day', () {
    _runTicker(DateTime(2026, 12, 8, 23, 58, 10), _minute, (async, ticks, _) {
      async.elapse(const Duration(minutes: 2));
      expect(ticks, [DateTime(2026, 12, 8, 23, 58), DateTime(2026, 12, 8, 23, 59), DateTime(2026, 12, 9)]);
    });
  });

  test('crosses the year end', () {
    _runTicker(DateTime(2026, 12, 31, 23, 59, 59), _second, (async, ticks, _) {
      async.elapse(_second);
      expect(ticks, [DateTime(2026, 12, 31, 23, 59, 59), DateTime(2027)]);
    });
  });

  test('ticks every second at second precision', () {
    _runTicker(DateTime(2026, 12, 8, 9, 41, 58, 600), _second, (async, ticks, _) {
      async.elapse(const Duration(seconds: 2));
      expect(ticks, [DateTime(2026, 12, 8, 9, 41, 58), DateTime(2026, 12, 8, 9, 41, 59), DateTime(2026, 12, 8, 9, 42)]);
    });
  });

  test('ticks on every quarter hour at quarter-hour precision', () {
    _runTicker(DateTime(2026, 12, 8, 9, 41, 30), const Duration(minutes: 15), (async, ticks, _) {
      async.elapse(const Duration(minutes: 3, seconds: 30));
      expect(ticks, [DateTime(2026, 12, 8, 9, 30), DateTime(2026, 12, 8, 9, 45)]);

      async.elapse(const Duration(minutes: 15));
      expect(ticks.last, DateTime(2026, 12, 8, 10));
    });
  });

  test('one tick per minute over an hour, with no timer left after cancel', () {
    fakeAsync((async) {
      final ticks = <DateTime>[];
      final subscription = _ticker.watch(_minute).listen(ticks.add);
      async.elapse(const Duration(hours: 1));
      expect(ticks, hasLength(61));
      expect(ticks.last, DateTime(2026, 12, 8, 10, 41));

      unawaited(subscription.cancel());
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
    }, initialTime: DateTime(2026, 12, 8, 9, 41, 30));
  });

  test('a pause stops ticking; a resume sends the time at once', () {
    _runTicker(DateTime(2026, 12, 8, 9, 41, 30), _minute, (async, ticks, subscription) {
      subscription.pause();
      async.elapse(const Duration(minutes: 5));
      expect(async.pendingTimers, isEmpty);

      subscription.resume();
      async.flushMicrotasks();
      expect(ticks, [DateTime(2026, 12, 8, 9, 41), DateTime(2026, 12, 8, 9, 46)]);

      async.elapse(const Duration(seconds: 30));
      expect(ticks.last, DateTime(2026, 12, 8, 9, 47));
    });
  });

  group('when the time it reads jumps', () {
    test('a timer firing a moment early sends nothing twice and ticks right after', () {
      _runShiftedTicker((async, ticks, _, shift) {
        shift.call(const Duration(milliseconds: -1));
        async.elapse(const Duration(seconds: 30));
        expect(ticks, [DateTime(2026, 12, 8, 9, 41)]);

        async.elapse(const Duration(milliseconds: 1));
        expect(ticks, [DateTime(2026, 12, 8, 9, 41), DateTime(2026, 12, 8, 9, 42)]);
      });
    });

    test('a system time set back shows on the next tick', () {
      _runShiftedTicker((async, ticks, _, shift) {
        shift.call(const Duration(hours: -2));
        async.elapse(const Duration(seconds: 30));
        expect(ticks.last, DateTime(2026, 12, 8, 7, 42));

        async.elapse(_minute);
        expect(ticks.last, DateTime(2026, 12, 8, 7, 43));
      });
    });
  });

  group('app resume', () {
    // The phone slept 9 minutes: the time moved on but the pending timer did not.
    test('ticks at once and lines up with the next minute again', () {
      _runShiftedTicker((async, ticks, _, shift) {
        shift.call(const Duration(minutes: 9));
        _resumeApp(binding);
        async.flushMicrotasks();
        expect(ticks, [DateTime(2026, 12, 8, 9, 41), DateTime(2026, 12, 8, 9, 50)]);

        async.elapse(const Duration(seconds: 30));
        expect(ticks, [DateTime(2026, 12, 8, 9, 41), DateTime(2026, 12, 8, 9, 50), DateTime(2026, 12, 8, 9, 51)]);
        expect(async.pendingTimers, hasLength(1));
      });
    });

    // A listener refreshing on resume (the weather) needs the tick even when no new minute has started.
    test('ticks the same minute again when the app comes back within it', () {
      _runShiftedTicker((async, ticks, _, shift) {
        shift.call(const Duration(seconds: 10));
        _resumeApp(binding);
        async.flushMicrotasks();
        expect(ticks, [DateTime(2026, 12, 8, 9, 41), DateTime(2026, 12, 8, 9, 41)]);

        async.elapse(const Duration(seconds: 20));
        expect(ticks.last, DateTime(2026, 12, 8, 9, 42));
        expect(async.pendingTimers, hasLength(1));
      });
    });

    test('does nothing while the listener is paused', () {
      _runShiftedTicker((async, ticks, subscription, shift) {
        subscription.pause();
        shift.call(const Duration(minutes: 9));
        _resumeApp(binding);
        async.flushMicrotasks();
        expect(ticks, [DateTime(2026, 12, 8, 9, 41)]);
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('does nothing once the listener is gone', () {
      fakeAsync((async) {
        final ticks = <DateTime>[];
        unawaited(_ticker.watch(_minute).listen(ticks.add).cancel());
        async.flushMicrotasks();

        _resumeApp(binding);
        async.flushMicrotasks();
        expect(ticks, isEmpty);
        expect(async.pendingTimers, isEmpty);
      }, initialTime: DateTime(2026, 12, 8, 9, 41, 30));
    });
  });
}

// Listens in fake time starting at start; the test moves time with async.elapse.
void _runTicker(DateTime start, Duration interval, void Function(FakeAsync async, List<DateTime> ticks, StreamSubscription<DateTime> subscription) body) {
  fakeAsync((async) {
    final ticks = <DateTime>[];
    final subscription = _ticker.watch(interval).listen(ticks.add);
    async.flushMicrotasks();
    body.call(async, ticks, subscription);
    unawaited(subscription.cancel());
    async.flushMicrotasks();
  }, initialTime: start);
}

// Minute ticks from 09:41:30 where the time read is the fake time plus an offset,
// so a test can move the system time without moving the timers.
void _runShiftedTicker(
  void Function(FakeAsync async, List<DateTime> ticks, StreamSubscription<DateTime> subscription, void Function(Duration offset) shift) body,
) {
  fakeAsync((async) {
    var offset = Duration.zero;
    withClock(Clock(() => async.getClock(DateTime(2026, 12, 8, 9, 41, 30)).now().add(offset)), () {
      final ticks = <DateTime>[];
      final subscription = _ticker.watch(_minute).listen(ticks.add);
      async.flushMicrotasks();
      body.call(async, ticks, subscription, (value) => offset = value);
      unawaited(subscription.cancel());
      async.flushMicrotasks();
    });
  });
}

// Leaves the app and comes back, so AppLifecycleListener reports a resume.
void _resumeApp(TestWidgetsFlutterBinding binding) {
  const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ].forEach(binding.handleAppLifecycleStateChanged);
}
