import 'package:equatable/equatable.dart';

import 'reminder_entity.dart';

// A firing the user has not answered yet, with the reminder it came from.
final class FiredReminderEntity with Equatable {
  const FiredReminderEntity({required this.reminder, required this.firedAt, required this.logId});

  // Unanswered for this long, it counts as missed.
  static const answerWindow = Duration(minutes: 2);

  final ReminderEntity reminder;
  final DateTime firedAt;
  final int logId;

  DateTime get closesAt => firedAt.add(answerWindow);

  @override
  List<Object?> get props => [reminder, firedAt, logId];
}

enum ReminderAnswer { done, skipped }
