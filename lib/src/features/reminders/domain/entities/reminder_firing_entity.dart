import 'package:equatable/equatable.dart';

final class ReminderFiringEntity with Equatable {
  const ReminderFiringEntity({required this.firedAt, required this.logId, required this.reminderId});

  final DateTime firedAt;
  final int logId;
  final int reminderId;

  @override
  List<Object?> get props => [firedAt, logId, reminderId];
}
