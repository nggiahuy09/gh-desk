import 'package:drift/drift.dart';

import '../converters/json_value_converter.dart';

@DataClassName('SettingRow')
class SettingsTable extends Table {
  TextColumn get key => text().withLength(min: 1)();

  TextColumn get value => text().map(const JsonValueConverter())();

  @override
  Set<Column<Object>> get primaryKey => {key};

  @override
  String get tableName => 'settings';
}
