import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/src/features/network/domain/entities/mobile_data_usage_entity.dart';
import 'package:gh_deck/src/features/network/domain/entities/network_speed_entity.dart';
import 'package:gh_deck/src/features/network/domain/repositories/network_repo.dart';
import 'package:gh_deck/src/features/network/domain/usecases/watch_mobile_data_usage_uc.dart';

import '../../../../../helpers/fake_clock_repo.dart';

final _failure = GDUnknownException(StateError('no usage access'), StackTrace.empty);

void main() {
  late _FakeNetworkRepository network;

  setUp(() => network = _FakeNetworkRepository());

  Future<List<Either<GDException, MobileDataUsageEntity>>> watch(FakeClockRepository clock) async {
    final results = <Either<GDException, MobileDataUsageEntity>>[];
    final subscription = WatchMobileDataUsageUseCase(clock, network).execute(null).listen(results.add);
    addTearDown(subscription.cancel);
    await pumpEventQueue();
    return results;
  }

  test('the month starts again on the 1st, and last month no longer counts', () async {
    final clock = FakeClockRepository(DateTime(2026, 11, 30, 23, 59));
    network
      ..use(100, DateTime(2026, 10, 31, 23, 59))
      ..use(20, DateTime(2026, 11))
      ..use(3, DateTime(2026, 11, 30, 23, 59));
    final results = await watch(clock);
    expect(results, [_usage(month: 23, today: 3)]);

    clock.tick(DateTime(2026, 12));
    await pumpEventQueue();
    expect(results.last, _usage(month: 0, today: 0));

    network.use(7, DateTime(2026, 12, 1, 0, 0, 30));
    clock.tick(DateTime(2026, 12, 1, 0, 1));
    await pumpEventQueue();
    expect(results.last, _usage(month: 7, today: 7));
  });

  test('the month starts again after December too', () async {
    final clock = FakeClockRepository(DateTime(2026, 12, 31, 23, 59));
    network.use(50, DateTime(2026, 12, 31, 23));
    final results = await watch(clock);

    clock.tick(DateTime(2027));
    await pumpEventQueue();
    expect(results, [_usage(month: 50, today: 50), _usage(month: 0, today: 0)]);
  });

  test('at midnight inside the month only today starts again', () async {
    final clock = FakeClockRepository(DateTime(2026, 12, 8, 23, 59));
    network.use(50, DateTime(2026, 12, 8, 12));
    final results = await watch(clock);

    clock.tick(DateTime(2026, 12, 9));
    await pumpEventQueue();
    expect(results, [_usage(month: 50, today: 50), _usage(month: 50, today: 0)]);
  });

  // Android counts only part of the current hour when the range ends inside it.
  test('asks up to the next midnight and the next 1st, not up to now', () async {
    await watch(FakeClockRepository(DateTime(2026, 2, 28, 15, 30)));

    expect(network.ranges, [(DateTime(2026, 2, 28), DateTime(2026, 3)), (DateTime(2026, 2), DateTime(2026, 3))]);
  });

  // 23 and 25 hours long in New York; run with TZ=America/New_York to check it.
  test('a day with a clock change counts from midnight to midnight', () async {
    for (final day in [DateTime(2026, 3, 8), DateTime(2026, 11)]) {
      network = _FakeNetworkRepository()
        ..use(100, DateTime(day.year, day.month, day.day - 1, 23, 30))
        ..use(20, DateTime(day.year, day.month, day.day, 0, 30))
        ..use(3, DateTime(day.year, day.month, day.day, 23, 30))
        ..use(1000, DateTime(day.year, day.month, day.day + 1, 0, 30));

      expect((await watch(FakeClockRepository(day.add(const Duration(hours: 12))))).single.getRight().toNullable()?.todayBytes, 23, reason: '$day');
    }
  });

  test('a tick reads again, and unchanged usage is sent once', () async {
    final clock = FakeClockRepository();
    network.use(10, designNow);
    final results = await watch(clock);

    clock.tick(designNow.add(const Duration(minutes: 1)));
    await pumpEventQueue();
    expect(results, hasLength(1));

    network.use(5, designNow);
    clock.tick(designNow.add(const Duration(minutes: 2)));
    await pumpEventQueue();
    expect(results.last, _usage(month: 15, today: 15));
  });

  test('without usage access it is a failure, not 0, until a tick after access is granted', () async {
    final clock = FakeClockRepository();
    network
      ..use(10, designNow)
      ..failure = _failure;
    final results = await watch(clock);
    expect(results, [Left<GDException, MobileDataUsageEntity>(_failure)]);

    network.failure = null;
    // The clock sends the same minute again when the app resumes.
    clock.tick(designNow);
    await pumpEventQueue();
    expect(results.last, _usage(month: 10, today: 10));
  });

  test('a failed clock tick shows as a failure until the next one', () async {
    final clock = FakeClockRepository();
    final results = await watch(clock);

    clock.emitFailure(_failure);
    await pumpEventQueue();
    expect(results.last, Left<GDException, MobileDataUsageEntity>(_failure));

    clock.tick(designNow);
    await pumpEventQueue();
    expect(results.last, _usage(month: 0, today: 0));
  });
}

Either<GDException, MobileDataUsageEntity> _usage({required int month, required int today}) => Right(MobileDataUsageEntity(monthBytes: month, todayBytes: today));

// Counts the bytes the test used at given times, as Android would; throws nothing and never measures a speed.
final class _FakeNetworkRepository extends NetworkRepository {
  final _used = <(DateTime at, int bytes)>[];
  final ranges = <(DateTime from, DateTime to)>[];
  GDException? failure;

  void use(int bytes, DateTime at) => _used.add((at, bytes));

  @override
  Future<Either<GDException, int>> readMobileBytes({required DateTime from, required DateTime to}) async {
    ranges.add((from, to));
    if (failure case final failure?) return Left(failure);
    return Right(
      [
        for (final (at, bytes) in _used)
          if (!at.isBefore(from) && at.isBefore(to)) bytes,
      ].fold(0, (total, bytes) => total + bytes),
    );
  }

  @override
  Stream<Either<GDException, NetworkSpeedEntity>> watchSpeed() => const Stream.empty();
}
