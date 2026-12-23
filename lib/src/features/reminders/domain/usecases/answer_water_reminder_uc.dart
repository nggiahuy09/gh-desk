import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../../../water/domain/repositories/water_repo.dart';
import '../entities/fired_reminder_entity.dart';
import '../repositories/reminder_repo.dart';

// Logs a glass and answers the water reminder as done. False when it was already answered or missed; the glass still counts.
final class AnswerWaterReminderUseCase with GDUseCase<AnswerWaterReminderInput, bool> {
  const AnswerWaterReminderUseCase(this._reminderRepository, this._waterRepository);

  final ReminderRepository _reminderRepository;
  final WaterRepository _waterRepository;

  @override
  Future<Either<GDException, bool>> execute(AnswerWaterReminderInput input) async {
    final now = clock.now();
    return (await _waterRepository.add(input.ml, now)).fold((failure) async => Left(failure), (waterLogId) async {
      final answered = await _reminderRepository.answer(input.logId, ReminderAnswer.done, now);
      // The card stays open for another try, which would count this glass twice.
      if (answered.isLeft()) await _waterRepository.remove(waterLogId);
      return answered;
    });
  }
}

@immutable
final class AnswerWaterReminderInput {
  const AnswerWaterReminderInput({required this.logId, required this.ml});

  final int logId;
  final int ml;
}
