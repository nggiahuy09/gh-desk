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

  ReminderEntity withRule(ReminderRule rule) => _copyWith(activeHours: activeHours, rule: rule);

  // Null means all day.
  ReminderEntity withActiveHours(ReminderActiveHours? activeHours) => _copyWith(activeHours: activeHours);

  ReminderEntity withEnabled({required bool isEnabled}) => _copyWith(activeHours: activeHours, isEnabled: isEnabled);

  ReminderEntity _copyWith({required ReminderActiveHours? activeHours, ReminderRule? rule, bool? isEnabled}) => ReminderEntity(
    rule: rule ?? this.rule,
    type: type,
    id: id,
    activeHours: activeHours,
    title: title,
    isEnabled: isEnabled ?? this.isEnabled,
    isQuietDuringFocus: isQuietDuringFocus,
  );
}

enum ReminderType {
  water(RemixIcons.drop_line, label: _waterLabel, cardTitle: _waterTitle),
  eyeBreak(RemixIcons.eye_line, label: _eyeBreakLabel, cardBody: _eyeBreakBody, cardTitle: _eyeBreakTitle),
  standUp(RemixIcons.walk_line, label: _standUpLabel, cardBody: _standUpBody, cardTitle: _standUpTitle),
  bedtime(RemixIcons.moon_line, label: _bedtimeLabel, cardBody: _bedtimeBody, cardTitle: _bedtimeTitle),
  custom(RemixIcons.notification_3_line);

  const ReminderType(this.icon, {this.cardBody, this.cardTitle, this.label});

  final IconData icon;
  // Null for water, whose card shows today's amount, and for a custom reminder, which has only its title.
  final String Function(GDLocalizations strings)? cardBody;
  // Null for a custom reminder, which shows its own title.
  final String Function(GDLocalizations strings)? cardTitle;
  // Its name in Settings. Null for a custom reminder, as above.
  final String Function(GDLocalizations strings)? label;
}

String _waterLabel(GDLocalizations strings) => strings.reminderWaterLabel;

String _eyeBreakLabel(GDLocalizations strings) => strings.reminderEyeBreakLabel;

String _standUpLabel(GDLocalizations strings) => strings.reminderStandUpLabel;

String _bedtimeLabel(GDLocalizations strings) => strings.reminderBedtimeLabel;

String _waterTitle(GDLocalizations strings) => strings.reminderCardWaterTitle;

String _eyeBreakBody(GDLocalizations strings) => strings.reminderCardEyeBreakBody;

String _eyeBreakTitle(GDLocalizations strings) => strings.reminderCardEyeBreakTitle;

String _standUpBody(GDLocalizations strings) => strings.reminderCardStandUpBody;

String _standUpTitle(GDLocalizations strings) => strings.reminderCardStandUpTitle;

String _bedtimeBody(GDLocalizations strings) => strings.reminderCardBedtimeBody;

String _bedtimeTitle(GDLocalizations strings) => strings.reminderCardBedtimeTitle;
