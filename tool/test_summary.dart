import 'dart:convert';
import 'dart:io';

// Lists the tests that failed, from the files written by `flutter test --file-reporter json:<file>`:
// `fvm dart run tool/test_summary.dart <file>`. On GitHub Actions it also fills the run's summary page and marks each test in the PR.
void main(List<String> paths) {
  final summary = TestSummary.parse([for (final path in paths.where((path) => File(path).existsSync())) ...File(path).readAsLinesSync()], root: Directory.current.path);
  stdout.write(summary.toText());

  final summaryPath = Platform.environment['GITHUB_STEP_SUMMARY'];
  if (summaryPath == null) return;
  stdout.write(summary.toAnnotations());
  File(summaryPath).writeAsStringSync(summary.toMarkdown(), mode: FileMode.append);
}

final class TestSummary {
  TestSummary._(this._failures, {required this.passed, required this.skipped});

  // root is cut from file paths. A line that is not JSON is skipped: a killed run leaves its last line half written.
  factory TestSummary.parse(Iterable<String> lines, {required String root}) {
    final suites = <int, String>{};
    final running = <int, TestFailure>{};
    final failures = <TestFailure>[];
    var passed = 0;
    var skipped = 0;

    for (final line in lines) {
      switch (_decode(line)) {
        case {'type': 'start'}:
          // Ids start again in each file.
          failures.addAll(running.values);
          running.clear();
        case {'type': 'suite', 'suite': {'id': final int id, 'path': final String path}}:
          suites[id] = path.startsWith('$root/') ? path.substring(root.length + 1) : path;
        case {'type': 'testStart', 'test': {'id': final int id, 'name': final String name, 'suiteID': final int suiteId} && final Map<String, Object?> test}:
          // root_line is the test file's line when the test itself is declared in a helper.
          running[id] = TestFailure(file: suites[suiteId] ?? '', name: name, line: (test['root_line'] ?? test['line']) as int?);
        case {'type': 'error', 'testID': final int id, 'error': final String error}:
          running[id]?._errors.add(error.trimRight());
        case {'type': 'testDone', 'testID': final int id, 'result': final String result, 'hidden': final bool isHidden, 'skipped': final bool isSkipped}:
          final test = running.remove(id);
          if (test != null && result != 'success') {
            failures.add(test);
          } else if (isSkipped) {
            skipped++;
          } else if (!isHidden) {
            passed++;
          }
      }
    }
    // Started but never done: the run crashed or was stopped there.
    return TestSummary._([...failures, ...running.values], passed: passed, skipped: skipped);
  }

  final List<TestFailure> _failures;
  final int passed;
  final int skipped;

  static Object? _decode(String line) {
    try {
      return jsonDecode(line);
    } on FormatException {
      return null;
    }
  }

  List<TestFailure> get failures => List.unmodifiable(_failures);

  String get _title =>
      _failures.isEmpty ? 'No failed test found: the run stopped before or outside the tests, see the log above' : '${_failures.length} failed, $passed passed, $skipped skipped';

  String toText() {
    final buffer = StringBuffer('\n===== FAILED TESTS: $_title =====\n');
    for (final failure in failures) {
      buffer
        ..writeln('\n✗ ${failure.name}')
        ..writeln('  ${failure.location}')
        ..writeln(failure.message.split('\n').map((line) => '    $line').join('\n'));
    }
    return buffer.toString();
  }

  String toMarkdown() {
    final buffer = StringBuffer('## ❌ $_title\n');
    for (final failure in failures) {
      // A long fence, so an error that quotes Markdown code cannot close it.
      buffer.write('\n**${failure.name}**\n`${failure.location}`\n\n``````text\n${failure.message}\n``````\n');
    }
    return buffer.toString();
  }

  // GitHub reads these lines from the log and shows each on its file in the PR.
  String toAnnotations() => failures
      .map((failure) => '::error file=${_escapeProperty(failure.file)},line=${failure.line ?? 1},title=${_escapeProperty(failure.name)}::${_escape(failure.message)}\n')
      .join();

  static String _escape(String value) => value.replaceAll('%', '%25').replaceAll('\r', '%0D').replaceAll('\n', '%0A');

  static String _escapeProperty(String value) => _escape(value).replaceAll(':', '%3A').replaceAll(',', '%2C');
}

final class TestFailure {
  TestFailure({required this.file, required this.name, this.line});

  final String file;
  final String name;
  final int? line;

  static const _maxLines = 20;

  final List<String> _errors = [];

  String get location => line == null ? file : '$file:$line';

  // The full error stays in the log; a golden or widget failure can run to hundreds of lines.
  String get message {
    if (_errors.isEmpty) return 'Did not finish';
    final lines = _errors.join('\n').split('\n');
    return lines.length <= _maxLines ? lines.join('\n') : [...lines.take(_maxLines), '… ${lines.length - _maxLines} more lines in the log'].join('\n');
  }
}
