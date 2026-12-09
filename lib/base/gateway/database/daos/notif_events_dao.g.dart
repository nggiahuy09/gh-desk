// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notif_events_dao.dart';

// ignore_for_file: type=lint
mixin _$NotifEventsDaoMixin on DatabaseAccessor<GDDatabase> {
  $NotifEventsTableTable get notifEventsTable =>
      attachedDatabase.notifEventsTable;
  NotifEventsDaoManager get managers => NotifEventsDaoManager(this);
}

class NotifEventsDaoManager {
  final _$NotifEventsDaoMixin _db;
  NotifEventsDaoManager(this._db);
  $$NotifEventsTableTableTableManager get notifEventsTable =>
      $$NotifEventsTableTableTableManager(
        _db.attachedDatabase,
        _db.notifEventsTable,
      );
}
