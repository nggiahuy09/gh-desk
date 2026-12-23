import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../../../../../base/extensions/stream_extension.dart';
import '../../../clock/domain/entities/clock_precision_enum.dart';
import '../../../clock/domain/repositories/clock_repo.dart';
import '../entities/water_intake_entity.dart';
import '../repositories/water_repo.dart';

// Today's water. Nothing is deleted at midnight: the total moves on to the new local day's logs.
final class WatchTodayWaterUseCase with GDStreamUseCase<void, WaterIntakeEntity> {
  const WatchTodayWaterUseCase(this._clockRepository, this._waterRepository);

  final ClockRepository _clockRepository;
  final WaterRepository _waterRepository;

  // Ticks every minute so a changed system time or time zone also moves to the right day; only a new day starts a new query.
  @override
  Stream<Either<GDException, WaterIntakeEntity>> execute(void input) => _clockRepository
      .watchNow(ClockPrecision.minute)
      .map((result) => result.map((now) => DateTime(now.year, now.month, now.day)))
      .distinct()
      .switchMap((result) => result.fold((failure) => Stream.value(Left(failure)), _watchDay));

  // The end is the next calendar midnight, not 24 hours later: a day with a clock change is shorter or longer.
  Stream<Either<GDException, WaterIntakeEntity>> _watchDay(DateTime day) => _waterRepository
      .watchTotalMl(from: day, to: DateTime(day.year, day.month, day.day + 1))
      .combineLatestWith(
        _waterRepository.watchPreferences(),
        (total, preferences) => total.flatMap((totalMl) => preferences.map((preferences) => WaterIntakeEntity(preferences, totalMl))),
      );
}
