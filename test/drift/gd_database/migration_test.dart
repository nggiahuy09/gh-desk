import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    // Each test opens the old and the migrated database side by side.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    verifier = SchemaVerifier(GeneratedHelper());
  });

  // Compares every migrated schema with a fresh install of the target version, so a forgotten table, index or CHECK fails here.
  for (final (index, fromVersion) in GeneratedHelper.versions.indexed) {
    for (final toVersion in GeneratedHelper.versions.skip(index + 1)) {
      test('v$fromVersion migrates to the same schema as a fresh v$toVersion', () async {
        final database = GDDatabase((await verifier.schemaAt(fromVersion)).newConnection());
        addTearDown(database.close);

        await verifier.migrateAndValidate(database, toVersion);
      });
    }
  }

  test('v1 to v2 keeps every setting and adds empty reminder and water tables', () async {
    const settings = [
      v1.SettingsData(key: 'app.locale', value: '"vi"'),
      v1.SettingsData(key: 'feature.weather.enabled', value: 'true'),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: GDDatabase.new,
      createItems: (batch, oldDb) => batch.insertAll(oldDb.settings, settings),
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.settings).get(), [for (final row in settings) v2.SettingsData(key: row.key, value: row.value)]);
        expect(await newDb.select(newDb.reminders).get(), isEmpty);
        expect(await newDb.select(newDb.reminderLogs).get(), isEmpty);
        expect(await newDb.select(newDb.waterLogs).get(), isEmpty);
      },
    );
  });

  test('v2 to v3 keeps every reminder, log and glass and adds empty notification and cache tables', () async {
    const setting = v2.SettingsData(key: 'app.locale', value: '"vi"');
    const reminder = v2.RemindersData(
      id: 1,
      type: 'water',
      ruleKind: 'interval',
      intervalMinutes: 60,
      activeFromMinute: 480,
      activeToMinute: 1320,
      enabled: 1,
      quietDuringFocus: 1,
    );
    const log = v2.ReminderLogsData(id: 1, reminderId: 1, firedAt: '2026-12-09T09:00:00.000 +07:00', outcome: 'done', resolvedAt: '2026-12-09T09:00:20.000 +07:00');
    const glass = v2.WaterLogsData(id: 1, ml: 250, at: '2026-12-09T09:00:20.000 +07:00');

    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: GDDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(oldDb.settings, setting)
          ..insert(oldDb.reminders, reminder)
          ..insert(oldDb.reminderLogs, log)
          ..insert(oldDb.waterLogs, glass);
      },
      validateItems: (newDb) async {
        // Each table keeps its v2 shape, so rows compare by their JSON form across the two generated schemas.
        expect([for (final row in await newDb.select(newDb.settings).get()) row.toJson()], [setting.toJson()]);
        expect([for (final row in await newDb.select(newDb.reminders).get()) row.toJson()], [reminder.toJson()]);
        expect([for (final row in await newDb.select(newDb.reminderLogs).get()) row.toJson()], [log.toJson()]);
        expect([for (final row in await newDb.select(newDb.waterLogs).get()) row.toJson()], [glass.toJson()]);
        expect(await newDb.select(newDb.notifEvents).get(), isEmpty);
        expect(await newDb.select(newDb.cacheItems).get(), isEmpty);
      },
    );
  });
}
