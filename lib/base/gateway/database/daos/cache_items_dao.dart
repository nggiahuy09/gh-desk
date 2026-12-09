import 'package:drift/drift.dart';

import '../gd_database.dart';
import '../tables/cache_items_table.dart';

part 'cache_items_dao.g.dart';

@DriftAccessor(tables: [CacheItemsTable])
final class CacheItemsDao extends DatabaseAccessor<GDDatabase> with _$CacheItemsDaoMixin {
  CacheItemsDao(super.attachedDatabase);

  // The row's json is decoded JSON (List/Map hold dynamic); the caller's datasource builds the typed value.
  Future<CacheItemRow?> find(String key) => (select(cacheItemsTable)..where((row) => row.key.equals(key))).getSingleOrNull();

  Future<void> write({required String key, required Object json, required DateTime fetchedAt, required Duration ttl}) =>
      into(cacheItemsTable).insertOnConflictUpdate(CacheItemsTableCompanion.insert(key: key, json: json, fetchedAt: fetchedAt, ttl: ttl));

  Future<bool> remove(String key) async => await (delete(cacheItemsTable)..where((row) => row.key.equals(key))).go() > 0;
}
