// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cache_items_dao.dart';

// ignore_for_file: type=lint
mixin _$CacheItemsDaoMixin on DatabaseAccessor<GDDatabase> {
  $CacheItemsTableTable get cacheItemsTable => attachedDatabase.cacheItemsTable;
  CacheItemsDaoManager get managers => CacheItemsDaoManager(this);
}

class CacheItemsDaoManager {
  final _$CacheItemsDaoMixin _db;
  CacheItemsDaoManager(this._db);
  $$CacheItemsTableTableTableManager get cacheItemsTable =>
      $$CacheItemsTableTableTableManager(
        _db.attachedDatabase,
        _db.cacheItemsTable,
      );
}
