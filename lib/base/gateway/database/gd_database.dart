import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:logging/logging.dart';

import 'daos/settings_dao.dart';
import 'tables/settings_table.dart';

part 'gd_database.g.dart';

// Bumping schemaVersion needs `make-migrations` (see CONTEXT.md) and a step in onUpgrade.
@DriftDatabase(tables: [SettingsTable], daos: [SettingsDao])
final class GDDatabase extends _$GDDatabase {
  GDDatabase(super.e);

  GDDatabase.open() : super(driftDatabase(name: 'gh_deck'));

  static final _log = Logger('Database');

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      _log.info('Database opened at v${details.versionNow} (was ${details.versionBefore ?? 'new'})');
    },
  );

  @override
  int get schemaVersion => 1;
}
