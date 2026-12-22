import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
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

  test('a writeTransaction keeps other connections from writing between its read and its write', () async {
    // Two connections to one file are the point here.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);
    final folder = await Directory.systemTemp.createTemp('gd_database_test');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/shared.sqlite');
    final first = _openWithoutWaiting(file);
    addTearDown(first.close);
    await first.settingsDao.write('count', 1);
    final second = _openWithoutWaiting(file);
    addTearDown(second.close);

    await first.writeTransaction(() async {
      final count = await first.settingsDao.read('count', (json) => json as int);
      await expectLater(second.settingsDao.write('count', 10), throwsA(isA<SqliteException>().having((error) => error.resultCode, 'resultCode', 5)));
      await first.settingsDao.write('count', count! + 1);
    });

    expect(await second.settingsDao.read('count', (json) => json as int), 2);
  });
}

// With no busy timeout a locked write fails at once, so no test depends on how long SQLite waits: in debug builds on Linux and
// Android the Dart profiler's signals cut that wait short.
GDDatabase _openWithoutWaiting(File file) => GDDatabase(NativeDatabase(file, setup: (database) => database.execute('PRAGMA journal_mode = WAL')));

Future<Object?> _pragma(GDDatabase database, String name) async => (await database.customSelect('PRAGMA $name').getSingle()).data.values.single;
