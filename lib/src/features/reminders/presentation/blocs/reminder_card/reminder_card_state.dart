part of 'reminder_card_bloc.dart';

@immutable
sealed class ReminderCardState with Equatable {
  const ReminderCardState({this.fired});

  // The firing on screen; null while there is none.
  final FiredReminderEntity? fired;

  @override
  List<Object?> get props => [fired];
}

final class ReminderCardHiddenState extends ReminderCardState {
  const ReminderCardHiddenState();
}

final class ReminderCardShownState extends ReminderCardState {
  const ReminderCardShownState({required FiredReminderEntity super.fired});
}

// The last tap was not saved; the card stays open for another try.
final class ReminderCardSaveErrorState extends ReminderCardState {
  const ReminderCardSaveErrorState({required FiredReminderEntity super.fired});
}
