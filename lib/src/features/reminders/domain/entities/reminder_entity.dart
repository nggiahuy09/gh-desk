import 'package:equatable/equatable.dart';

import 'reminder_active_hours.dart';
import 'reminder_rule.dart';

final class ReminderEntity with Equatable {
  ReminderEntity({required this.rule, required this.type, required this.id, this.activeHours, this.title, this.isEnabled = true, this.isQuietDuringFocus = true}) {
    if (title?.isEmpty ?? type == ReminderType.custom) {
      throw ArgumentError.value(title, 'title', 'Must be non-empty when supplied or when the reminder is custom');
    }
  }

  final ReminderActiveHours? activeHours;
  final ReminderRule rule;
  final ReminderType type;
  final String? title;
  final int id;
  final bool isEnabled;
  final bool isQuietDuringFocus;

  @override
  List<Object?> get props => [activeHours, rule, type, title, id, isEnabled, isQuietDuringFocus];
}

enum ReminderType { water, eyeBreak, standUp, bedtime, custom }
