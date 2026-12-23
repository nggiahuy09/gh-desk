import 'package:equatable/equatable.dart';

final class ReminderActiveHours with Equatable {
  ReminderActiveHours({required this.fromMinute, required this.toMinute}) {
    RangeError.checkValueInInterval(fromMinute, 0, 1439, 'fromMinute');
    RangeError.checkValueInInterval(toMinute, 0, 1439, 'toMinute');
    if (fromMinute == toMinute) throw ArgumentError.value(toMinute, 'toMinute', 'Must differ from fromMinute');
  }

  // 08:00 to 22:00, unless the user picks others.
  static const int defaultFromMinute = 8 * 60;
  static const int defaultToMinute = 22 * 60;

  final int fromMinute;
  final int toMinute;

  // The opening minute is included and the closing minute is excluded.
  bool containsMinute(int minute) {
    if (minute < 0 || minute > 1439) return false;
    return fromMinute < toMinute ? minute >= fromMinute && minute < toMinute : minute >= fromMinute || minute < toMinute;
  }

  @override
  List<Object?> get props => [fromMinute, toMinute];
}
