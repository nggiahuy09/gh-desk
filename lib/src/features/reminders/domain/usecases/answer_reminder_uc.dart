import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/fired_reminder_entity.dart';
import '../repositories/reminder_repo.dart';

// False when the firing was already answered or missed.
final class AnswerReminderUseCase with GDUseCase<AnswerReminderInput, bool> {
  const AnswerReminderUseCase(this._repository);

  final ReminderRepository _repository;

  @override
  Future<Either<GDException, bool>> execute(AnswerReminderInput input) => _repository.answer(input.logId, input.answer, clock.now());
}

@immutable
final class AnswerReminderInput {
  const AnswerReminderInput(this.answer, this.logId);

  final ReminderAnswer answer;
  final int logId;
}
