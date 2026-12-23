import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/reminder_entity.dart';
import '../repositories/reminder_repo.dart';

// Applies one change to the stored reminder, not to a copy on screen that may be behind. False when it no longer exists.
final class UpdateReminderUseCase with GDUseCase<UpdateReminderInput, bool> {
  const UpdateReminderUseCase(this._repository);

  final ReminderRepository _repository;

  @override
  Future<Either<GDException, bool>> execute(UpdateReminderInput input) => TaskEither(
    () => _repository.findById(input.id),
  ).flatMap((reminder) => reminder == null ? TaskEither<GDException, bool>.right(false) : TaskEither(() => _repository.update(input.change.call(reminder)))).run();
}

@immutable
final class UpdateReminderInput {
  const UpdateReminderInput(this.id, this.change);

  final int id;
  final ReminderEntity Function(ReminderEntity reminder) change;
}
