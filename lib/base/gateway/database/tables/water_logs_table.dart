import 'package:drift/drift.dart';

@DataClassName('WaterLogRow')
class WaterLogsTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get ml => integer()();

  DateTimeColumn get at => dateTime()();

  @override
  List<String> get customConstraints => const ['CHECK (ml > 0)'];

  @override
  String get tableName => 'water_logs';
}
