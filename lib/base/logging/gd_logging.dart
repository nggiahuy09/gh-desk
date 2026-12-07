import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

abstract final class GDLogging {
  static StreamSubscription<LogRecord>? _subscription;

  static void init({Level? level, void Function(String entry)? sink}) {
    final output = sink ?? (entry) => debugPrint(entry);
    Logger.root.level = level ?? (kReleaseMode ? Level.INFO : Level.ALL);
    unawaited(_subscription?.cancel());
    _subscription = Logger.root.onRecord.listen((record) => output.call(format(record)));
  }

  @visibleForTesting
  static Future<void> reset() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  static String format(LogRecord record) {
    final buffer = StringBuffer('${record.time.toIso8601String()} ${record.level.name} [${record.loggerName}] ${record.message}');
    if (record.error != null) buffer.write('\n  error: ${record.error}');
    if (record.stackTrace != null) buffer.write('\n${record.stackTrace}');
    return buffer.toString();
  }
}
