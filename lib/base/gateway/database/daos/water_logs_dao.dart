import 'package:drift/drift.dart';

import '../gd_database.dart';
import '../tables/water_logs_table.dart';

part 'water_logs_dao.g.dart';

@DriftAccessor(tables: [WaterLogsTable])
final class WaterLogsDao extends DatabaseAccessor<GDDatabase> with _$WaterLogsDaoMixin {
  WaterLogsDao(super.attachedDatabase);

  Future<int> add(int ml, DateTime at) => into(waterLogsTable).insert(WaterLogsTableCompanion.insert(ml: ml, at: at));

  Future<bool> remove(int id) async => await (delete(waterLogsTable)..where((row) => row.id.equals(id))).go() > 0;

  Stream<int> watchTotalMl({required DateTime from, required DateTime to}) {
    final total = waterLogsTable.ml.sum();
    return (selectOnly(waterLogsTable)
          ..addColumns([total])
          ..where(waterLogsTable.at.isBiggerOrEqualValue(from) & waterLogsTable.at.isSmallerThanValue(to)))
        .map((row) => row.read(total) ?? 0)
        .watchSingle();
  }

  // Drift compares DateTime columns by instant, but ORDER BY sees the stored text, which carries each value's own UTC offset.
  Stream<WaterLogRow?> watchLatest({required DateTime from, required DateTime to}) =>
      (select(waterLogsTable)
            ..where((row) => row.at.isBiggerOrEqualValue(from) & row.at.isSmallerThanValue(to))
            ..orderBy([(row) => OrderingTerm.desc(row.at.julianday), (row) => OrderingTerm.desc(row.id)])
            ..limit(1))
          .watchSingleOrNull();
}
