import 'dart:convert';

import 'package:drift/drift.dart';

@DataClassName('SettingRow')
class SettingsTable extends Table {
  TextColumn get key => text().withLength(min: 1)();

  TextColumn get value => text().map(const SettingValueConverter())();

  @override
  Set<Column<Object>> get primaryKey => {key};

  @override
  String get tableName => 'settings';
}

// Stores any JSON value (bool, num, String, List, Map) as its JSON text.
final class SettingValueConverter extends TypeConverter<Object, String> {
  const SettingValueConverter();

  @override
  Object fromSql(String fromDb) => jsonDecode(fromDb) as Object;

  @override
  String toSql(Object value) => jsonEncode(value);
}
