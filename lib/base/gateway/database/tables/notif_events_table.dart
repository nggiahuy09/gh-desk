import 'package:drift/drift.dart';

// Phone notifications caught by the listener; holds message content, so it is never logged.
@DataClassName('NotifEventRow')
class NotifEventsTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  // Android StatusBarNotification.getKey(): a re-post with the same key updates its row.
  TextColumn get sourceKey => text().withLength(min: 1).unique()();

  TextColumn get package => text().withLength(min: 1)();

  TextColumn get title => text().nullable()();

  TextColumn get body => text().nullable()();

  DateTimeColumn get postedAt => dateTime()();

  BoolColumn get seen => boolean().withDefault(const Constant(false))();

  @override
  String get tableName => 'notif_events';
}
