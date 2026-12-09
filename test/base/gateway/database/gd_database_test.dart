import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:logging/logging.dart';

import '../../../helpers/log_capture.dart';

void main() {
  late GDDatabase database;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    addTearDown(database.close);
  });

  test('a new database is created at schema v3 with every table', () async {
    final records = captureLogs();

    final tables = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name")
        .map((row) => row.read<String>('name'))
        .get();

    expect(tables, ['cache_items', 'notif_events', 'reminder_logs', 'reminders', 'settings', 'water_logs']);
    expect(await _pragma(database, 'user_version'), 3);
    expect(records.where((r) => r.level == Level.INFO).map((r) => r.message), ['Database opened at v3 (was new)']);
  });

  test('foreign keys are enforced on every connection', () async {
    expect(await _pragma(database, 'foreign_keys'), 1);
  });
}

Future<Object?> _pragma(GDDatabase database, String name) async => (await database.customSelect('PRAGMA $name').getSingle()).data.values.single;
