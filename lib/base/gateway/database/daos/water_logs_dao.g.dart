// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'water_logs_dao.dart';

// ignore_for_file: type=lint
mixin _$WaterLogsDaoMixin on DatabaseAccessor<GDDatabase> {
  $WaterLogsTableTable get waterLogsTable => attachedDatabase.waterLogsTable;
  WaterLogsDaoManager get managers => WaterLogsDaoManager(this);
}

class WaterLogsDaoManager {
  final _$WaterLogsDaoMixin _db;
  WaterLogsDaoManager(this._db);
  $$WaterLogsTableTableTableManager get waterLogsTable =>
      $$WaterLogsTableTableTableManager(
        _db.attachedDatabase,
        _db.waterLogsTable,
      );
}
