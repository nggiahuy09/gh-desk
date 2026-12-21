import 'package:equatable/equatable.dart';

sealed class ReminderRule with Equatable {
  const ReminderRule();
}

final class IntervalReminderRule extends ReminderRule {
  IntervalReminderRule(this.intervalMinutes) {
    RangeError.checkValueInInterval(intervalMinutes, 1, 1440, 'intervalMinutes');
  }

  final int intervalMinutes;

  @override
  List<Object?> get props => [intervalMinutes];
}

final class DailyReminderRule extends ReminderRule {
  DailyReminderRule(this.minuteOfDay) {
    RangeError.checkValueInInterval(minuteOfDay, 0, 1439, 'minuteOfDay');
  }

  final int minuteOfDay;

  @override
  List<Object?> get props => [minuteOfDay];
}
