import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/test_summary.dart';

Map<String, Object?> _suite(int id, String path) => {
  'type': 'suite',
  'suite': {'id': id, 'path': path},
};

Map<String, Object?> _start(int id, String name, {int suiteId = 0, int? line, int? rootLine}) => {
  'type': 'testStart',
  'test': {'id': id, 'name': name, 'suiteID': suiteId, 'line': line, 'root_line': ?rootLine},
};

Map<String, Object?> _error(int id, String error) => {'type': 'error', 'testID': id, 'error': error, 'stackTrace': '', 'isFailure': true};

Map<String, Object?> _done(int id, {String result = 'success', bool isHidden = false, bool isSkipped = false}) => {
  'type': 'testDone',
  'testID': id,
  'result': result,
  'hidden': isHidden,
  'skipped': isSkipped,
};

TestSummary _parse(List<Map<String, Object?>> events, {String? lastLine}) => TestSummary.parse([...events.map(jsonEncode), ?lastLine], root: '/work/gh-desk');

void main() {
  test('lists only failed tests, with file, line and error, and counts the rest', () {
    final summary = _parse([
      {'type': 'start'},
      _suite(0, '/work/gh-desk/test/a_test.dart'),
      _start(1, 'loading a_test.dart'),
      _done(1, isHidden: true),
      _start(2, 'works', line: 5),
      _done(2),
      _start(3, 'is skipped', line: 9),
      _done(3, isSkipped: true),
      _start(4, 'breaks', line: 300, rootLine: 12),
      _error(4, 'Expected: 1\n  Actual: 2\n'),
      _done(4, result: 'failure'),
    ]);

    expect((summary.passed, summary.skipped), (1, 1));
    expect(summary.failures.single.location, 'test/a_test.dart:12');
    expect(summary.toText(), contains('1 failed, 1 passed, 1 skipped'));
    expect(summary.toText(), contains('✗ breaks\n  test/a_test.dart:12\n    Expected: 1\n      Actual: 2\n'));
    expect(summary.toMarkdown(), contains('**breaks**\n`test/a_test.dart:12`\n\n``````text\nExpected: 1\n  Actual: 2\n``````'));
  });

  test('a file that does not load and a test cut off by a crash are listed too', () {
    final summary = _parse([
      _suite(0, '/work/gh-desk/test/a_test.dart'),
      _start(1, 'loading a_test.dart'),
      _error(1, 'Compilation failed'),
      _done(1, result: 'error', isHidden: true),
      _start(2, 'hangs', line: 3),
    ], lastLine: '{"type":"testDo');

    expect(summary.failures.map((failure) => (failure.name, failure.location, failure.message)), [
      ('loading a_test.dart', 'test/a_test.dart', 'Compilation failed'),
      ('hangs', 'test/a_test.dart:3', 'Did not finish'),
    ]);
  });

  test('annotations escape what GitHub would read as syntax', () {
    final summary = _parse([
      _suite(0, '/work/gh-desk/test/a_test.dart'),
      _start(1, 'a: b, c', line: 7),
      _error(1, '100%\nwrong'),
      _done(1, result: 'error'),
    ]);

    expect(summary.toAnnotations(), '::error file=test/a_test.dart,line=7,title=a%3A b%2C c::100%25%0Awrong\n');
  });

  test('a long error is cut and a run without failed tests says so', () {
    final summary = _parse([_start(1, 'long'), _error(1, List.generate(50, (index) => 'line $index').join('\n')), _done(1, result: 'error')]);
    expect(summary.failures.single.message.split('\n'), hasLength(21));
    expect(summary.failures.single.message, endsWith('… 30 more lines in the log'));

    expect(_parse(const []).toText(), contains('No failed test found'));
  });
}
