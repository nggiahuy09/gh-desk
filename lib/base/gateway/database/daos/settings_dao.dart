import 'package:drift/drift.dart';

import '../gd_database.dart';
import '../tables/settings_table.dart';

part 'settings_dao.g.dart';

@DriftAccessor(tables: [SettingsTable])
final class SettingsDao extends DatabaseAccessor<GDDatabase> with _$SettingsDaoMixin {
  SettingsDao(super.attachedDatabase);

  Future<Object?> read(String key) => _valueOf(key).getSingleOrNull();

  Stream<Object?> watch(String key) => _valueOf(key).watchSingleOrNull();

  Future<void> write(String key, Object value) => into(settingsTable).insertOnConflictUpdate(SettingsTableCompanion.insert(key: key, value: value));

  Future<bool> remove(String key) async => await (delete(settingsTable)..where((row) => row.key.equals(key))).go() > 0;

  Selectable<Object> _valueOf(String key) => (select(settingsTable)..where((row) => row.key.equals(key))).map((row) => row.value);
}
