import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../../../../../base/extensions/stream_extension.dart';
import '../../../clock/domain/entities/clock_precision_enum.dart';
import '../../../clock/domain/repositories/clock_repo.dart';
import '../entities/water_intake_entity.dart';
import '../entities/water_preferences_entity.dart';
import '../repositories/water_repo.dart';

typedef _DayReads = (Either<GDException, int> totalMl, Either<GDException, WaterLogEntity?> latestLog, Either<GDException, WaterPreferencesEntity> preferences);

// Today's water. Nothing is deleted at midnight: the total moves on to the new local day's logs.
final class WatchTodayWaterUseCase with GDStreamUseCase<void, WaterIntakeEntity> {
  const WatchTodayWaterUseCase(this._clockRepository, this._waterRepository);

  final ClockRepository _clockRepository;
  final WaterRepository _waterRepository;

  // Ticks every minute so a changed system time or time zone also moves to the right day; only a new day starts a new query,
  // or the next tick after a failed read, which would otherwise stay failed until something is written.
  @override
  Stream<Either<GDException, WaterIntakeEntity>> execute(void input) {
    var hasFailedRead = false;
    return _clockRepository
        .watchNow(ClockPrecision.minute)
        .map((result) => result.map((now) => DateTime(now.year, now.month, now.day)))
        .distinct((previous, next) => previous == next && !hasFailedRead)
        .switchMap<_DayReads>((result) => result.fold((failure) => Stream.value((Left(failure), const Right(null), const Right(WaterPreferencesEntity()))), _watchDay))
        .map((reads) {
          final (total, latestLog, preferences) = reads;
          hasFailedRead = total.isLeft() || latestLog.isLeft() || preferences.isLeft();
          // The total still shows when the others cannot be read: with the default preferences, and nothing to undo.
          return total.map(
            (totalMl) => WaterIntakeEntity(preferences.getOrElse((_) => const WaterPreferencesEntity()), totalMl, latestLog: latestLog.getOrElse((_) => null)),
          );
        });
  }

  // The end is the next calendar midnight, not 24 hours later: a day with a clock change is shorter or longer.
  Stream<_DayReads> _watchDay(DateTime day) {
    final nextDay = DateTime(day.year, day.month, day.day + 1);
    return _waterRepository.watchTotalMl(from: day, to: nextDay).combineLatestWith(_waterRepository.watchLatest(), (total, latest) => (total, latest)).combineLatestWith(
      _waterRepository.watchPreferences(),
      (logs, preferences) {
        final (total, latest) = logs;
        return (total, latest.map((log) => log == null || log.at.isBefore(day) || !log.at.isBefore(nextDay) ? null : log), preferences);
      },
    );
  }
}
