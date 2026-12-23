part of 'reminder_card_bloc.dart';

@immutable
sealed class ReminderCardEvent {
  const ReminderCardEvent();
}

final class _ReminderCardWatchEvent extends ReminderCardEvent {
  const _ReminderCardWatchEvent();
}

// Handled one at a time, so a check that was reading while the user answered never brings the answered card back.
sealed class _ReminderCardStepEvent extends ReminderCardEvent {
  const _ReminderCardStepEvent();
}

final class _ReminderCardCheckEvent extends _ReminderCardStepEvent {
  const _ReminderCardCheckEvent();
}

// Carries the firing on screen, so a second tap never answers the next one.
sealed class ReminderCardTapEvent extends _ReminderCardStepEvent {
  const ReminderCardTapEvent(this.logId);

  final int logId;
}

final class ReminderCardAnswerEvent extends ReminderCardTapEvent {
  const ReminderCardAnswerEvent(this.answer, super.logId);

  final ReminderAnswer answer;
}

final class ReminderCardSnoozeEvent extends ReminderCardTapEvent {
  const ReminderCardSnoozeEvent(super.logId);
}

final class ReminderCardWaterEvent extends ReminderCardTapEvent {
  const ReminderCardWaterEvent({required int logId, required this.ml}) : super(logId);

  final int ml;
}
