import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../l10n/gd_strings.dart';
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

enum ReminderType {
  water(RemixIcons.drop_line, cardTitle: _waterTitle),
  eyeBreak(RemixIcons.eye_line, cardBody: _eyeBreakBody, cardTitle: _eyeBreakTitle),
  standUp(RemixIcons.walk_line, cardBody: _standUpBody, cardTitle: _standUpTitle),
  bedtime(RemixIcons.moon_line, cardBody: _bedtimeBody, cardTitle: _bedtimeTitle),
  custom(RemixIcons.notification_3_line);

  const ReminderType(this.icon, {this.cardBody, this.cardTitle});

  final IconData icon;
  // Null for water, whose card shows today's amount, and for a custom reminder, which has only its title.
  final String Function(GDLocalizations strings)? cardBody;
  // Null for a custom reminder, which shows its own title.
  final String Function(GDLocalizations strings)? cardTitle;
}

String _waterTitle(GDLocalizations strings) => strings.reminderCardWaterTitle;

String _eyeBreakBody(GDLocalizations strings) => strings.reminderCardEyeBreakBody;

String _eyeBreakTitle(GDLocalizations strings) => strings.reminderCardEyeBreakTitle;

String _standUpBody(GDLocalizations strings) => strings.reminderCardStandUpBody;

String _standUpTitle(GDLocalizations strings) => strings.reminderCardStandUpTitle;

String _bedtimeBody(GDLocalizations strings) => strings.reminderCardBedtimeBody;

String _bedtimeTitle(GDLocalizations strings) => strings.reminderCardBedtimeTitle;
