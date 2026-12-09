import 'package:drift/drift.dart';

import '../converters/json_value_converter.dart';

// Last good API response per key, kept after it expires so the UI can show stale data offline.
@DataClassName('CacheItemRow')
class CacheItemsTable extends Table {
  TextColumn get key => text().withLength(min: 1)();

  TextColumn get json => text().map(const JsonValueConverter())();

  DateTimeColumn get fetchedAt => dateTime()();

  IntColumn get ttl => integer().named('ttl_seconds').map(const DurationSecondsConverter())();

  @override
  Set<Column<Object>> get primaryKey => {key};

  @override
  List<String> get customConstraints => const ['CHECK (ttl_seconds > 0)'];

  @override
  String get tableName => 'cache_items';
}

// Whole seconds; a sub-second part is dropped.
final class DurationSecondsConverter extends TypeConverter<Duration, int> {
  const DurationSecondsConverter();

  @override
  Duration fromSql(int fromDb) => Duration(seconds: fromDb);

  @override
  int toSql(Duration value) => value.inSeconds;
}
