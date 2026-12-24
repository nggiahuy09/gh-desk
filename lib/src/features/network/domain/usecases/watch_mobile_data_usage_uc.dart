import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../../../../../base/extensions/stream_extension.dart';
import '../../../clock/domain/entities/clock_precision_enum.dart';
import '../../../clock/domain/repositories/clock_repo.dart';
import '../entities/mobile_data_usage_entity.dart';
import '../repositories/network_repo.dart';

// Mobile data used today and this month. Android keeps the history, so nothing is stored or reset: each read asks for the current day and month.
final class WatchMobileDataUsageUseCase with GDStreamUseCase<void, MobileDataUsageEntity> {
  const WatchMobileDataUsageUseCase(this._clockRepository, this._networkRepository);

  final ClockRepository _clockRepository;
  final NetworkRepository _networkRepository;

  // Reads again every minute and on every app resume, so usage access granted in system Settings shows up on the way back.
  @override
  Stream<Either<GDException, MobileDataUsageEntity>> execute(void input) => _clockRepository
      .watchNow(ClockPrecision.minute)
      .switchMap<Either<GDException, MobileDataUsageEntity>>((result) => result.fold((failure) => Stream.value(Left(failure)), (now) => Stream.fromFuture(_read(now))))
      .distinct();

  // Today first, so traffic between the two reads never leaves the month below today.
  // The ends are the next calendar midnights: a day with a clock change is shorter or longer than 24 hours.
  Future<Either<GDException, MobileDataUsageEntity>> _read(DateTime now) async {
    final today = await _networkRepository.readMobileBytes(from: DateTime(now.year, now.month, now.day), to: DateTime(now.year, now.month, now.day + 1));
    final month = await _networkRepository.readMobileBytes(from: DateTime(now.year, now.month), to: DateTime(now.year, now.month + 1));
    return today.flatMap((todayBytes) => month.map((monthBytes) => MobileDataUsageEntity(monthBytes: monthBytes, todayBytes: todayBytes)));
  }
}
