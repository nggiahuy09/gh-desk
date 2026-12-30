import 'dart:io';

import 'package:drift/drift.dart' show Migrator, driftRuntimeOptions;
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

  test('a file left half created by a killed app is created again', () async {
    final fresh = await _schemaOf(database);
    final leftover = GDDatabase(
      NativeDatabase.memory(
        setup: (database) => database
          ..execute('CREATE TABLE reminder_logs (reminder_id INTEGER)')
          ..execute('CREATE INDEX reminder_logs_reminder_id ON reminder_logs (reminder_id)'),
      ),
    );
    addTearDown(leftover.close);

    expect(await _schemaOf(leftover), fresh);
    expect(await _pragma(leftover, 'user_version'), 3);
  });

  test('a creation that fails part way leaves nothing behind, so the next start creates the file', () async {
    final folder = await Directory.systemTemp.createTemp('gd_database_test');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/partial.sqlite');
    // Room for the first tables only.
    final full = GDDatabase(NativeDatabase(file, setup: (database) => database.execute('PRAGMA max_page_count = 5')));
    await expectLater(_schemaOf(full), throwsA(isA<SqliteException>().having((error) => error.resultCode, 'resultCode', 13)));
    await full.close();

    int? leftovers;
    final next = GDDatabase(
      NativeDatabase(file, setup: (database) => leftovers = database.select('SELECT count(*) AS leftovers FROM sqlite_master').single['leftovers'] as int),
    );
    addTearDown(next.close);

    expect(await _schemaOf(next), await _schemaOf(database));
    expect(leftovers, 0);
  });

  test('a file the other engine created in the meantime keeps its data', () async {
    await database.settingsDao.write('count', 1);

    // As when this engine found the file new and then waited for the other one to create it.
    await database.migration.onCreate(Migrator(database));

    expect(await database.settingsDao.read('count', (json) => json as int), 1);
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

Future<List<String?>> _schemaOf(GDDatabase database) =>
    database.customSelect('SELECT sql FROM sqlite_master ORDER BY type, name').map((row) => row.readNullable<String>('sql')).get();

Future<Object?> _pragma(GDDatabase database, String name) async => (await database.customSelect('PRAGMA $name').getSingle()).data.values.single;
