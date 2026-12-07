import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';

List<LogRecord> captureLogs() {
  final records = <LogRecord>[];
  final previousLevel = Logger.root.level;
  Logger.root.level = Level.ALL;
  final subscription = Logger.root.onRecord.listen(records.add);
  addTearDown(() async {
    await subscription.cancel();
    Logger.root.level = previousLevel;
  });
  return records;
}
