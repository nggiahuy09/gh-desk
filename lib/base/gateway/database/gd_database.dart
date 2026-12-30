import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:logging/logging.dart';

import 'converters/json_value_converter.dart';
import 'daos/cache_items_dao.dart';
import 'daos/notif_events_dao.dart';
import 'daos/reminders_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/water_logs_dao.dart';
import 'gd_database.steps.dart';
import 'tables/cache_items_table.dart';
import 'tables/notif_events_table.dart';
import 'tables/reminder_logs_table.dart';
import 'tables/reminders_table.dart';
import 'tables/settings_table.dart';
import 'tables/water_logs_table.dart';

part 'gd_database.g.dart';

// Bumping schemaVersion needs `make-migrations` (see CONTEXT.md) and a step in onUpgrade.
@DriftDatabase(
  tables: [SettingsTable, RemindersTable, ReminderLogsTable, WaterLogsTable, NotifEventsTable, CacheItemsTable],
  daos: [SettingsDao, RemindersDao, WaterLogsDao, NotifEventsDao, CacheItemsDao],
)
final class GDDatabase extends _$GDDatabase {
  GDDatabase(super.e);

  // The foreground service's engine opens the same file: WAL lets one connection read while the other writes, and a busy writer is waited for.
  GDDatabase.open()
    : super(
        driftDatabase(
          name: 'gh_deck',
          native: DriftNativeOptions(
            setup: (database) => database
              ..execute('PRAGMA busy_timeout = 5000')
              ..execute('PRAGMA journal_mode = WAL'),
          ),
        ),
      );

  static Future<void> _from1To2(Migrator migrator, Schema2 schema) async {
    await migrator.createTable(schema.reminders);
    await migrator.createTable(schema.reminderLogs);
    await migrator.createIndex(schema.reminderLogsReminderId);
    await migrator.createTable(schema.waterLogs);
  }

  static Future<void> _from2To3(Migrator migrator, Schema3 schema) async {
    await migrator.createTable(schema.notifEvents);
    await migrator.createTable(schema.cacheItems);
  }

  static final OnUpgrade _upgrade = stepByStep(from1To2: _from1To2, from2To3: _from2To3);

  static final _log = Logger('Database');

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => _migrate(migrator, schemaVersion),
    onUpgrade: (migrator, _, to) => _migrate(migrator, to),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      _log.info('Database opened at v${details.versionNow} (was ${details.versionBefore ?? 'new'})');
    },
  );

  @override
  int get schemaVersion => 3;

  // All or nothing, version included. Drift alone runs each statement by itself and stores the version last,
  // so an app killed in between would leave a file that no later start can open.
  Future<void> _migrate(Migrator migrator, int to) => transaction(() async {
    // A write that changes nothing takes the write lock, waiting for the other engine, which may have migrated the file since drift read the version.
    await customStatement('PRAGMA application_id = 0');
    final from = (await customSelect('PRAGMA user_version').getSingle()).read<int>('user_version');
    if (from == to) return;

    if (from == 0) {
      // Left by an app killed while creating the file, before this was one transaction. Nothing was ever stored in it.
      for (final entity in allSchemaEntities.toList().reversed) {
        await migrator.drop(entity);
      }
      await migrator.createAll();
    } else {
      await _upgrade(migrator, from, to);
    }
    await customStatement('PRAGMA user_version = $to');
  });

  // For a transaction that reads before it writes. The no-op write takes the write lock first, waiting for the other engine;
  // without it, SQLite fails the later write at once with "database is locked" if the other engine wrote after the read.
  Future<T> writeTransaction<T>(Future<T> Function() body) => transaction(() async {
    await customStatement('UPDATE settings SET key = key WHERE 0');
    return body.call();
  });
}
