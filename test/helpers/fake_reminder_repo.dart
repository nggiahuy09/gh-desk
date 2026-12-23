import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/fired_reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_rule.dart';
import 'package:gh_deck/src/features/reminders/domain/repositories/reminder_repo.dart';

// The answering side of the reminders, in memory. Set a failure to make every check or save answer it.
final class FakeReminderRepository extends Fake implements ReminderRepository {
  final _firings = StreamController<Either<GDException, int>>.broadcast();
  final _unanswered = <FiredReminderEntity>[];
  // How each firing ended, by log id: done, skipped, snoozed or missed.
  final outcomes = <int, String>{};

  GDException? readFailure;
  GDException? saveFailure;
  int _lastLogId = 0;

  // As the service does: stored first, then reported. An unreported one is found by the next check only.
  int fire(ReminderType type, DateTime firedAt, {String? title, bool isReported = true}) {
    final logId = ++_lastLogId;
    _unanswered.add(
      FiredReminderEntity(
        reminder: ReminderEntity(rule: IntervalReminderRule(60), type: type, id: logId, title: title),
        firedAt: firedAt,
        logId: logId,
      ),
    );
    if (isReported) _firings.add(Right(logId));
    return logId;
  }

  @override
  Stream<Either<GDException, int>> watchFirings() => _firings.stream;

  @override
  Future<Either<GDException, List<FiredReminderEntity>>> findUnanswered() async {
    final failure = readFailure;
    return failure == null ? Right([..._unanswered]) : Left(failure);
  }

  @override
  Future<Either<GDException, void>> closeUnansweredOutside({required DateTime openAfter, required DateTime openUntil, required DateTime at}) async {
    for (final fired in [..._unanswered]) {
      if (!fired.firedAt.isAfter(openAfter) || fired.firedAt.isAfter(openUntil)) _resolve(fired.logId, 'missed');
    }
    return const Right(null);
  }

  @override
  Future<Either<GDException, bool>> answer(int logId, ReminderAnswer answer, DateTime at) async => _save(logId, answer.name);

  @override
  Future<Either<GDException, bool>> snooze(int logId, {required DateTime at, required DateTime until}) async => _save(logId, 'snoozed');

  Either<GDException, bool> _save(int logId, String outcome) {
    final failure = saveFailure;
    return failure == null ? Right(_resolve(logId, outcome)) : Left(failure);
  }

  bool _resolve(int logId, String outcome) {
    final count = _unanswered.length;
    _unanswered.removeWhere((fired) => fired.logId == logId);
    if (_unanswered.length == count) return false;
    outcomes[logId] = outcome;
    return true;
  }
}

// What GDInjection provides to the ReminderCardBloc on the lock screen; reset after the test.
void registerReminderRepository([FakeReminderRepository? repository]) {
  getIt.registerSingleton<ReminderRepository>(repository ?? FakeReminderRepository());
  addTearDown(getIt.reset);
}
