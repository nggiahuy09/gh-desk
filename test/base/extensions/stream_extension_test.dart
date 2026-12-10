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
}
