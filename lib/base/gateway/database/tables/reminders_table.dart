import 'package:drift/drift.dart';

// Times of day are minutes after midnight (0..1439); active hours with from > to run past midnight.
@DataClassName('ReminderRow')
class RemindersTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get type => textEnum<ReminderType>()();

  // Null for built-in types, which show their localized name.
  TextColumn get title => text().withLength(min: 1).nullable()();

  TextColumn get ruleKind => textEnum<ReminderRuleKind>()();

  IntColumn get intervalMinutes => integer().nullable()();

  IntColumn get dailyAtMinute => integer().nullable()();

  IntColumn get activeFromMinute => integer().nullable()();

  IntColumn get activeToMinute => integer().nullable()();

  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  BoolColumn get quietDuringFocus => boolean().withDefault(const Constant(true))();

  @override
  List<String> get customConstraints => const [
    "CHECK (type <> 'custom' OR title IS NOT NULL)",
    "CHECK ((rule_kind = 'interval') = (interval_minutes IS NOT NULL))",
    "CHECK ((rule_kind = 'daily') = (daily_at_minute IS NOT NULL))",
    'CHECK (interval_minutes BETWEEN 1 AND 1440)',
    'CHECK (daily_at_minute BETWEEN 0 AND 1439)',
    'CHECK ((active_from_minute IS NULL) = (active_to_minute IS NULL))',
    'CHECK (active_from_minute BETWEEN 0 AND 1439 AND active_to_minute BETWEEN 0 AND 1439 AND active_from_minute <> active_to_minute)',
  ];

  @override
  String get tableName => 'reminders';
}

// Stored by name: renaming a value needs a migration.
enum ReminderType { water, eyeBreak, standUp, bedtime, custom }

enum ReminderRuleKind { interval, daily }
