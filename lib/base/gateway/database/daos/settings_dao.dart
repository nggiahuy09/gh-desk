import 'package:drift/drift.dart';

import '../gd_database.dart';
import '../tables/settings_table.dart';

part 'settings_dao.g.dart';

@DriftAccessor(tables: [SettingsTable])
final class SettingsDao extends DatabaseAccessor<GDDatabase> with _$SettingsDaoMixin {
  SettingsDao(super.attachedDatabase);

  // JSON arrays and objects decode as List<dynamic> / Map<String, dynamic>, so each read names its own conversion.
  Future<T?> read<T extends Object>(String key, T Function(Object json) fromJson) => _valueOf(key).map(fromJson).getSingleOrNull();

  Stream<T?> watch<T extends Object>(String key, T Function(Object json) fromJson) => _valueOf(key).map(fromJson).watchSingleOrNull();

  Future<void> write(String key, Object json) => into(settingsTable).insertOnConflictUpdate(SettingsTableCompanion.insert(key: key, value: json));

  Future<bool> remove(String key) async => await (delete(settingsTable)..where((row) => row.key.equals(key))).go() > 0;

  Selectable<Object> _valueOf(String key) => (select(settingsTable)..where((row) => row.key.equals(key))).map((row) => row.value);
}
