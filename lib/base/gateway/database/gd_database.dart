import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:logging/logging.dart';

import 'daos/reminders_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/water_logs_dao.dart';
import 'gd_database.steps.dart';
import 'tables/reminder_logs_table.dart';
import 'tables/reminders_table.dart';
import 'tables/settings_table.dart';
import 'tables/water_logs_table.dart';

part 'gd_database.g.dart';

// Bumping schemaVersion needs `make-migrations` (see CONTEXT.md) and a step in onUpgrade.
@DriftDatabase(tables: [SettingsTable, RemindersTable, ReminderLogsTable, WaterLogsTable], daos: [SettingsDao, RemindersDao, WaterLogsDao])
final class GDDatabase extends _$GDDatabase {
  GDDatabase(super.e);

  GDDatabase.open() : super(driftDatabase(name: 'gh_deck'));

  static Future<void> _from1To2(Migrator migrator, Schema2 schema) async {
    await migrator.createTable(schema.reminders);
    await migrator.createTable(schema.reminderLogs);
    await migrator.createIndex(schema.reminderLogsReminderId);
    await migrator.createTable(schema.waterLogs);
  }

  static final _log = Logger('Database');

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: stepByStep(from1To2: _from1To2),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      _log.info('Database opened at v${details.versionNow} (was ${details.versionBefore ?? 'new'})');
    },
  );

  @override
  int get schemaVersion => 2;
}
