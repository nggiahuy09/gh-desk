import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/logging/gd_logging.dart';
import 'package:logging/logging.dart';

void main() {
  tearDown(() async {
    await GDLogging.reset();
    Logger.root.level = Level.INFO;
  });

  test('format puts level, logger and message on the first line, then error and stack', () {
    final stack = StackTrace.current;
    final entry = GDLogging.format(LogRecord(Level.SEVERE, 'Sync failed', 'Ble', StateError('gone'), stack));
    final lines = entry.split('\n');

    expect(lines.first, endsWith(' SEVERE [Ble] Sync failed'));
    expect(lines[1], '  error: Bad state: gone');
    expect(entry, endsWith(stack.toString()));
  });

  test('format is one line when there is no error', () {
    expect(GDLogging.format(LogRecord(Level.INFO, 'hello', 'Home')).split('\n'), hasLength(1));
  });

  test('init sends records at or above the level to the sink', () {
    final entries = <String>[];
    GDLogging.init(level: Level.WARNING, sink: entries.add);

    Logger('Weather')
      ..info('fetched')
      ..warning('stale cache');

    expect(entries, hasLength(1));
    expect(entries.single, contains('WARNING [Weather] stale cache'));
  });

  test('init again replaces the previous sink', () {
    final first = <String>[];
    final second = <String>[];
    GDLogging.init(level: Level.ALL, sink: first.add);
    GDLogging.init(level: Level.ALL, sink: second.add);

    Logger('Weather').info('fetched');

    expect(first, isEmpty);
    expect(second, hasLength(1));
  });
}
