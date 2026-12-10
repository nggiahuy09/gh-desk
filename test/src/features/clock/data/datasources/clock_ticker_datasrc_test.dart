import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/src/features/clock/data/datasources/clock_ticker_datasrc.dart';

const _minute = Duration(minutes: 1);
const _second = Duration(seconds: 1);

void main() {
  const ticker = ClockTickerDatasource();

  // Listens in fake time starting at start; the test moves time with async.elapse.
  void runTicker(DateTime start, Duration interval, void Function(FakeAsync async, List<DateTime> ticks, StreamSubscription<DateTime> subscription) body) {
    fakeAsync((async) {
      final ticks = <DateTime>[];
      final subscription = ticker.watch(interval).listen(ticks.add);
      async.flushMicrotasks();
      body.call(async, ticks, subscription);
      unawaited(subscription.cancel());
      async.flushMicrotasks();
    }, initialTime: start);
  }

  test('sends the current minute at once, cut down to the minute', () {
    runTicker(DateTime(2026, 12, 8, 9, 41, 30, 250), _minute, (_, ticks, _) => expect(ticks, [DateTime(2026, 12, 8, 9, 41)]));
  });

  test('ticks exactly on the next minute, not before', () {
    runTicker(DateTime(2026, 12, 8, 9, 41, 30), _minute, (async, ticks, _) {
      async.elapse(const Duration(seconds: 29, milliseconds: 999));
      expect(ticks, [DateTime(2026, 12, 8, 9, 41)]);

      async.elapse(const Duration(milliseconds: 1));
      expect(ticks, [DateTime(2026, 12, 8, 9, 41), DateTime(2026, 12, 8, 9, 42)]);
    });
  });

  test('crosses the hour and midnight into the next day', () {
    runTicker(DateTime(2026, 12, 8, 23, 58, 10), _minute, (async, ticks, _) {
      async.elapse(const Duration(minutes: 2));
      expect(ticks, [DateTime(2026, 12, 8, 23, 58), DateTime(2026, 12, 8, 23, 59), DateTime(2026, 12, 9)]);
    });
  });

  test('crosses the year end', () {
    runTicker(DateTime(2026, 12, 31, 23, 59, 59), _second, (async, ticks, _) {
      async.elapse(_second);
      expect(ticks, [DateTime(2026, 12, 31, 23, 59, 59), DateTime(2027)]);
    });
  });

  test('ticks every second at second precision', () {
    runTicker(DateTime(2026, 12, 8, 9, 41, 58, 600), _second, (async, ticks, _) {
      async.elapse(const Duration(seconds: 2));
      expect(ticks, [DateTime(2026, 12, 8, 9, 41, 58), DateTime(2026, 12, 8, 9, 41, 59), DateTime(2026, 12, 8, 9, 42)]);
    });
  });

  test('one tick per minute over an hour, with no timer left after cancel', () {
    fakeAsync((async) {
      final ticks = <DateTime>[];
      final subscription = ticker.watch(_minute).listen(ticks.add);
      async.elapse(const Duration(hours: 1));
      expect(ticks, hasLength(61));
      expect(ticks.last, DateTime(2026, 12, 8, 10, 41));

      unawaited(subscription.cancel());
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
    }, initialTime: DateTime(2026, 12, 8, 9, 41, 30));
  });

  test('a pause stops ticking; a resume sends the time at once', () {
    runTicker(DateTime(2026, 12, 8, 9, 41, 30), _minute, (async, ticks, subscription) {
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
    // The fake time plus offset, so a test can move the system time without moving the timers.
    void runShiftedTicker(void Function(FakeAsync async, List<DateTime> ticks, void Function(Duration offset) shift) body) {
      fakeAsync((async) {
        var offset = Duration.zero;
        withClock(Clock(() => async.getClock(DateTime(2026, 12, 8, 9, 41, 30)).now().add(offset)), () {
          final ticks = <DateTime>[];
          final subscription = ticker.watch(_minute).listen(ticks.add);
          async.flushMicrotasks();
          body.call(async, ticks, (value) => offset = value);
          unawaited(subscription.cancel());
          async.flushMicrotasks();
        });
      });
    }

    test('a timer firing a moment early sends nothing twice and ticks right after', () {
      runShiftedTicker((async, ticks, shift) {
        shift.call(const Duration(milliseconds: -1));
        async.elapse(const Duration(seconds: 30));
        expect(ticks, [DateTime(2026, 12, 8, 9, 41)]);

        async.elapse(const Duration(milliseconds: 1));
        expect(ticks, [DateTime(2026, 12, 8, 9, 41), DateTime(2026, 12, 8, 9, 42)]);
      });
    });

    test('a system time set back shows on the next tick', () {
      runShiftedTicker((async, ticks, shift) {
        shift.call(const Duration(hours: -2));
        async.elapse(const Duration(seconds: 30));
        expect(ticks.last, DateTime(2026, 12, 8, 7, 42));

        async.elapse(_minute);
        expect(ticks.last, DateTime(2026, 12, 8, 7, 43));
      });
    });
  });
}
