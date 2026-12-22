import 'dart:async';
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

  test('a writeTransaction that reads first makes the other connection wait instead of failing', () async {
    // Two connections to one file are the point here.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);
    final folder = await Directory.systemTemp.createTemp('gd_database_test');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/shared.sqlite');
    final first = _openShared(file);
    addTearDown(first.close);
    await first.settingsDao.write('count', 1);
    final second = _openShared(file);
    addTearDown(second.close);
    await second.settingsDao.read('count', (json) => json as int);

    final hasRead = Completer<void>();
    final increment = first.writeTransaction(() async {
      final count = await first.settingsDao.read('count', (json) => json as int);
      hasRead.complete();
      // Long enough for the other connection's write to reach SQLite while this one is still open.
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await first.settingsDao.write('count', count! + 1);
    });
    await hasRead.future;
    await second.settingsDao.write('other', true);
    await increment;

    expect(await second.settingsDao.read('count', (json) => json as int), 2);
  });
}

// The settings GDDatabase.open gives each engine's connection, each in its own isolate as in the app.
GDDatabase _openShared(File file) => GDDatabase(
  NativeDatabase.createInBackground(
    file,
    setup: (database) => database
      ..execute('PRAGMA busy_timeout = 5000')
      ..execute('PRAGMA journal_mode = WAL'),
  ),
);

Future<Object?> _pragma(GDDatabase database, String name) async => (await database.customSelect('PRAGMA $name').getSingle()).data.values.single;
