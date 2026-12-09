import 'package:drift/drift.dart';

import '../gd_database.dart';
import '../tables/notif_events_table.dart';

part 'notif_events_dao.g.dart';

@DriftAccessor(tables: [NotifEventsTable])
final class NotifEventsDao extends DatabaseAccessor<GDDatabase> with _$NotifEventsDaoMixin {
  NotifEventsDao(super.attachedDatabase);

  // A re-post with the same sourceKey replaces the content; it counts as new again only when title or body changed.
  Future<void> upsert({required String sourceKey, required String package, required String? title, required String? body, required DateTime postedAt}) =>
      into(notifEventsTable).insert(
        NotifEventsTableCompanion.insert(sourceKey: sourceKey, package: package, title: Value(title), body: Value(body), postedAt: postedAt),
        onConflict: DoUpdate.withExcluded(
          (old, excluded) => NotifEventsTableCompanion.custom(
            package: excluded.package,
            title: excluded.title,
            body: excluded.body,
            postedAt: excluded.postedAt,
            seen: old.seen & old.title.isExp(excluded.title) & old.body.isExp(excluded.body),
          ),
          target: [notifEventsTable.sourceKey],
        ),
      );

  // Drift compares DateTime columns by instant, but ORDER BY sees the stored text, which carries each value's own UTC offset.
  Stream<List<NotifEventRow>> watchAll() => (select(notifEventsTable)..orderBy([(row) => OrderingTerm.desc(row.postedAt.julianday), (row) => OrderingTerm.desc(row.id)])).watch();

  Stream<int> watchUnseenCount() {
    final count = notifEventsTable.id.count();
    return (selectOnly(notifEventsTable)
          ..addColumns([count])
          ..where(notifEventsTable.seen.equals(false)))
        .map((row) => row.read(count) ?? 0)
        .watchSingle();
  }

  Future<bool> markSeen(int id) async =>
      await (update(notifEventsTable)..where((row) => row.id.equals(id) & row.seen.equals(false))).write(const NotifEventsTableCompanion(seen: Value(true))) > 0;

  Future<int> markAllSeen() => (update(notifEventsTable)..where((row) => row.seen.equals(false))).write(const NotifEventsTableCompanion(seen: Value(true)));

  Future<bool> remove(int id) async => await (delete(notifEventsTable)..where((row) => row.id.equals(id))).go() > 0;

  Future<int> removePostedBefore(DateTime cutoff) => (delete(notifEventsTable)..where((row) => row.postedAt.isSmallerThanValue(cutoff))).go();
}
