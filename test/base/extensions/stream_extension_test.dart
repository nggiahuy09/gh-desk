import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/extensions/stream_extension.dart';

void main() {
  late StreamController<int> numbers;
  late StreamController<String> letters;

  setUp(() {
    numbers = StreamController<int>();
    letters = StreamController<String>();
  });

  Stream<String> combined() => numbers.stream.combineLatestWith(letters.stream, (number, letter) => '$number$letter');

  test('waits for both, then emits on every event of either with the latest of each', () async {
    final emitted = expectLater(combined(), emitsInOrder(['1a', '2a', '2b', emitsDone]));

    numbers.add(1);
    await pumpEventQueue();
    letters.add('a');
    await pumpEventQueue();
    numbers.add(2);
    await pumpEventQueue();
    letters.add('b');
    await numbers.close();
    await letters.close();

    await emitted;
  });

  test('keeps going after one stream ends, and ends once both have', () async {
    final emitted = expectLater(combined(), emitsInOrder(['1a', '1b', emitsDone]));

    numbers.add(1);
    letters.add('a');
    await pumpEventQueue();
    await numbers.close();
    letters.add('b');
    await pumpEventQueue();
    await letters.close();

    await emitted;
  });

  test('passes errors through without ending', () async {
    final emitted = expectLater(combined(), emitsInOrder([emitsError(isStateError), '1a']));

    numbers
      ..addError(StateError('boom'))
      ..add(1);
    letters.add('a');

    await emitted;
  });

  test('cancelling cancels both sources', () async {
    var cancelled = 0;
    numbers = StreamController<int>(onCancel: () => cancelled++);
    letters = StreamController<String>(onCancel: () => cancelled++);
    final subscription = combined().listen((_) {});
    await pumpEventQueue();

    await subscription.cancel();

    expect(cancelled, 2);
  });

  test('unpaused keeps the source running while its listener is paused, and holds every event back', () async {
    final received = <int>[];
    final subscription = numbers.stream.unpaused.listen(received.add);
    numbers.add(1);
    await pumpEventQueue();

    subscription.pause();
    numbers
      ..add(2)
      ..add(3);
    await pumpEventQueue();
    expect(numbers.isPaused, isFalse);
    expect(received, [1]);

    subscription.resume();
    await pumpEventQueue();
    expect(received, [1, 2, 3]);

    await subscription.cancel();
    expect(numbers.hasListener, isFalse);
  });

  test('unpaused passes errors and the end through', () async {
    final emitted = expectLater(numbers.stream.unpaused, emitsInOrder([emitsError(isStateError), 1, emitsDone]));

    numbers
      ..addError(StateError('boom'))
      ..add(1);
    await numbers.close();

    await emitted;
  });

  group('switchMap', () {
    late Map<int, StreamController<String>> inners;

    setUp(() => inners = {1: StreamController<String>(), 2: StreamController<String>()});

    Stream<String> switched() => numbers.stream.switchMap((number) => inners[number]!.stream);

    test('follows only the latest inner stream and ends once both have', () async {
      final emitted = expectLater(switched(), emitsInOrder(['a', 'b', 'c', emitsDone]));

      numbers.add(1);
      await pumpEventQueue();
      inners[1]!.add('a');
      await pumpEventQueue();
      numbers.add(2);
      await pumpEventQueue();
      expect(inners[1]!.hasListener, isFalse);
      inners[1]!.add('dropped');
      inners[2]!.add('b');
      await numbers.close();
      await pumpEventQueue();
      inners[2]!.add('c');
      await inners[2]!.close();

      await emitted;
    });

    test('goes on after an inner stream ends, and passes errors of either through', () async {
      final emitted = expectLater(switched(), emitsInOrder(['a', emitsError(isStateError), emitsError(isArgumentError), 'b', emitsDone]));

      numbers.add(1);
      inners[1]!.add('a');
      await inners[1]!.close();
      await pumpEventQueue();
      numbers.addError(StateError('source'));
      await pumpEventQueue();
      numbers.add(2);
      inners[2]!
        ..addError(ArgumentError('inner'))
        ..add('b');
      await inners[2]!.close();
      await pumpEventQueue();
      await numbers.close();

      await emitted;
    });

    test('pausing and cancelling reach the source and the inner stream', () async {
      final subscription = switched().listen((_) {});
      numbers.add(1);
      await pumpEventQueue();

      subscription.pause();
      expect((numbers.isPaused, inners[1]!.isPaused), (true, true));
      subscription.resume();
      expect((numbers.isPaused, inners[1]!.isPaused), (false, false));

      await subscription.cancel();
      expect((numbers.hasListener, inners[1]!.hasListener), (false, false));
    });
  });
}
