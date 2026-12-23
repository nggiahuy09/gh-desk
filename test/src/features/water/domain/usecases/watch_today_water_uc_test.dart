import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/water/data/datasources/local/water_local_datasrc.dart';
import 'package:gh_deck/src/features/water/data/repositories/water_repo_impl.dart';
import 'package:gh_deck/src/features/water/domain/entities/water_intake_entity.dart';
import 'package:gh_deck/src/features/water/domain/entities/water_preferences_entity.dart';
import 'package:gh_deck/src/features/water/domain/repositories/water_repo.dart';
import 'package:gh_deck/src/features/water/domain/usecases/watch_today_water_uc.dart';

import '../../../../../helpers/fake_clock_repo.dart';
import '../../../../../helpers/log_capture.dart';

void main() {
  late GDDatabase database;
  late WaterRepository water;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    getIt.registerSingleton(WaterLocalDatasource(database));
    water = WaterRepositoryImpl();
  });

  tearDown(() async {
    await getIt.reset();
    await database.close();
  });

  Future<List<Either<GDException, WaterIntakeEntity>>> watch(FakeClockRepository clock) async {
    final results = <Either<GDException, WaterIntakeEntity>>[];
    final subscription = WatchTodayWaterUseCase(clock, water).execute(null).listen(results.add);
    addTearDown(subscription.cancel);
    await pumpEventQueue();
    return results;
  }

  test('the total starts again at midnight and yesterday no longer changes it', () async {
    final clock = FakeClockRepository(DateTime(2026, 12, 8, 23, 59));
    final yesterday = (await water.add(250, DateTime(2026, 12, 8, 23, 59, 59))).getRight().toNullable()!;
    final results = await watch(clock);
    expect(_totals(results), [250]);

    clock.tick(DateTime(2026, 12, 9));
    await pumpEventQueue();
    expect(_totals(results), [250, 0]);

    await water.add(150, DateTime(2026, 12, 9));
    await pumpEventQueue();
    expect(_totals(results).last, 150);

    await water.remove(yesterday);
    await pumpEventQueue();
    expect(_totals(results).last, 150);
  });

  test('the latest glass is only one of today: none before the first one, nor after midnight', () async {
    final clock = FakeClockRepository(DateTime(2026, 12, 8, 23, 59));
    await water.add(500, DateTime(2026, 12, 7, 23));
    final results = await watch(clock);
    expect(results.last.getRight().toNullable()?.latestLog, isNull);

    await water.add(250, DateTime(2026, 12, 8, 23, 59, 30));
    await pumpEventQueue();
    expect(results.last.getRight().toNullable()?.latestLog?.ml, 250);

    clock.tick(DateTime(2026, 12, 9));
    await pumpEventQueue();
    expect(results.last.getRight().toNullable()?.latestLog, isNull);
  });

  test('a glass dated later, from a clock that was set wrong, does not hide the latest one of today', () async {
    await water.add(500, DateTime(2026, 12, 10, 9));
    await water.add(250, designNow);

    expect((await watch(FakeClockRepository())).last.getRight().toNullable()?.latestLog?.ml, 250);
  });

  test('a tick within the day sends nothing new', () async {
    final clock = FakeClockRepository(DateTime(2026, 12, 8, 9, 41));
    final results = await watch(clock);

    clock.tick(DateTime(2026, 12, 8, 9, 42));
    await pumpEventQueue();

    expect(_totals(results), [0]);
  });

  test('a clock set back a day shows that day again', () async {
    final clock = FakeClockRepository(DateTime(2026, 12, 9, 8));
    await water.add(250, DateTime(2026, 12, 8, 10));
    final results = await watch(clock);

    clock.tick(DateTime(2026, 12, 8, 20));
    await pumpEventQueue();

    expect(_totals(results), [0, 250]);
  });

  // 23 and 25 hours long in New York; run with TZ=America/New_York to check it.
  test('a day with a clock change counts from midnight to midnight', () async {
    for (final day in [DateTime(2026, 3, 8), DateTime(2026, 11)]) {
      await water.add(100, DateTime(day.year, day.month, day.day - 1, 23, 30));
      await water.add(250, DateTime(day.year, day.month, day.day, 0, 30));
      await water.add(500, DateTime(day.year, day.month, day.day, 23, 30));
      await water.add(150, DateTime(day.year, day.month, day.day + 1, 0, 30));

      expect(_totals(await watch(FakeClockRepository(day.add(const Duration(hours: 12))))), [750], reason: '$day');
    }
  });

  test('a new goal or glass applies to the water already drunk', () async {
    await water.add(1250, designNow);
    final results = await watch(FakeClockRepository());
    const preferences = WaterPreferencesEntity(glassSize: WaterGlassSize.ml500, goalMl: 2500);

    await water.savePreferences(preferences);
    await pumpEventQueue();

    final intake = results.last.getRight().toNullable();
    expect((intake?.preferences, intake?.totalMl), (preferences, 1250));
  });

  test('a failed tick shows as a failure until the next one', () async {
    final clock = FakeClockRepository();
    await water.add(250, designNow);
    final results = await watch(clock);
    final failure = GDUnknownException(StateError('no clock'), StackTrace.empty);

    clock.emitFailure(failure);
    await pumpEventQueue();
    expect(results.last, Left<GDException, WaterIntakeEntity>(failure));

    clock.tick(designNow.add(const Duration(minutes: 1)));
    await pumpEventQueue();
    expect(_totals(results).last, 250);
  });

  test('a failed read of the logs is a failure, not 0 ml', () async {
    await database.customStatement('DROP TABLE water_logs');

    final results = await watch(FakeClockRepository());

    expect(results.single.isLeft(), isTrue);
  });

  test('a failed read of the logs is tried again at the next tick, then ticks are skipped again', () async {
    final clock = FakeClockRepository();
    await water.add(250, designNow);
    await database.customStatement('ALTER TABLE water_logs RENAME TO water_logs_away');
    final results = await watch(clock);
    expect(_totals(results), [null]);

    await database.customStatement('ALTER TABLE water_logs_away RENAME TO water_logs');
    clock.tick(designNow.add(const Duration(minutes: 1)));
    await pumpEventQueue();
    expect(_totals(results), [null, 250]);

    clock.tick(designNow.add(const Duration(minutes: 2)));
    await pumpEventQueue();
    expect(_totals(results), [null, 250]);
  });

  test('preferences that are not valid JSON give the defaults with a warning, and the total still shows', () async {
    final logs = captureLogs();
    await water.add(250, designNow);
    for (final json in ['{"goalMl":', 'null']) {
      await database.customStatement("INSERT OR REPLACE INTO settings (key, value) VALUES ('water.preferences', '$json')");

      final intake = (await watch(FakeClockRepository())).last.getRight().toNullable();
      expect((intake?.preferences, intake?.totalMl), (const WaterPreferencesEntity(), 250), reason: json);
      expect(logs.last.message, 'Water preferences failed to load');
    }
  });

  test('a latest glass that cannot be read leaves nothing to undo, with a warning, and the total still shows', () async {
    final logs = captureLogs();
    // Noon UTC on 8 December as a Julian day number: a time to SQLite, but not one Dart can parse.
    await database.customStatement("INSERT INTO water_logs (ml, at) VALUES (250, '2461383.0')");

    expect((await watch(FakeClockRepository())).last, const Right<GDException, WaterIntakeEntity>(WaterIntakeEntity(WaterPreferencesEntity(), 250)));
    expect(logs.last.message, 'Latest glass failed to load');
  });

  test('preferences that failed to load are read again at the next tick', () async {
    const preferences = WaterPreferencesEntity(goalMl: 3000);
    final clock = FakeClockRepository();
    await water.savePreferences(preferences);
    await database.customStatement('ALTER TABLE settings RENAME TO settings_away');
    final results = await watch(clock);
    expect(results, const [Right<GDException, WaterIntakeEntity>(WaterIntakeEntity(WaterPreferencesEntity(), 0))]);

    await database.customStatement('ALTER TABLE settings_away RENAME TO settings');
    clock.tick(designNow.add(const Duration(minutes: 1)));
    await pumpEventQueue();
    expect(results.last, const Right<GDException, WaterIntakeEntity>(WaterIntakeEntity(preferences, 0)));
  });
}

List<int?> _totals(List<Either<GDException, WaterIntakeEntity>> results) => [for (final result in results) result.getRight().toNullable()?.totalMl];
