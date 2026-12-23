import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/clock/domain/repositories/clock_repo.dart';
import 'package:gh_deck/src/features/water/data/datasources/local/water_local_datasrc.dart';
import 'package:gh_deck/src/features/water/data/repositories/water_repo_impl.dart';
import 'package:gh_deck/src/features/water/domain/entities/water_intake_entity.dart';
import 'package:gh_deck/src/features/water/domain/entities/water_preferences_entity.dart';
import 'package:gh_deck/src/features/water/domain/repositories/water_repo.dart';
import 'package:gh_deck/src/features/water/presentation/blocs/water_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../helpers/fake_clock_repo.dart';
import '../../../../../helpers/log_capture.dart';

const _empty = WaterIntakeEntity(WaterPreferencesEntity(), 0);

void main() {
  late FakeClockRepository clockRepository;
  late GDDatabase database;

  setUp(() {
    clockRepository = FakeClockRepository();
    database = GDDatabase(NativeDatabase.memory());
    getIt
      ..registerSingleton<ClockRepository>(clockRepository)
      ..registerSingleton(WaterLocalDatasource(database))
      ..registerSingleton<WaterRepository>(WaterRepositoryImpl());
  });

  tearDown(() async {
    await getIt.reset();
    await database.close();
  });

  test('starts loading, then shows today', () async {
    final bloc = WaterBloc();
    addTearDown(bloc.close);
    expect(bloc.state, const WaterLoadingState());

    await pumpEventQueue();

    expect(bloc.state, const WaterLoadedState(intake: _empty));
  });

  test(
    'each glass is logged at the current time and adds up',
    () => withClock(Clock.fixed(designNow), () async {
      final bloc = await _loadedBloc();

      bloc
        ..add(const WaterGlassAddEvent(250))
        ..add(const WaterGlassAddEvent(500));
      await pumpEventQueue();

      expect(bloc.state.intake?.totalMl, 750);
      expect(bloc.state.intake?.latestLog, WaterLogEntity(at: designNow, id: 2, ml: 500));
    }),
  );

  test(
    'undo takes back the latest glass, and a second tap on the same one takes nothing more',
    () => withClock(Clock.fixed(designNow), () async {
      final bloc = await _loadedBloc();
      bloc
        ..add(const WaterGlassAddEvent(250))
        ..add(const WaterGlassAddEvent(500));
      await pumpEventQueue();
      final logId = bloc.state.intake!.latestLog!.id;

      bloc
        ..add(WaterGlassUndoEvent(logId))
        ..add(WaterGlassUndoEvent(logId));
      await pumpEventQueue();

      expect(bloc.state.intake?.totalMl, 250);
      expect(bloc.state.intake?.latestLog?.ml, 250);
    }),
  );

  test('a glass that cannot be logged is reported each time, and what was shown stays', () async {
    final records = captureLogs();
    final bloc = await _loadedBloc();
    final states = expectLater(
      bloc.stream,
      emitsInOrder(const [WaterSaveErrorState(intake: _empty), WaterLoadedState(intake: _empty), WaterSaveErrorState(intake: _empty), WaterLoadedState(intake: _empty)]),
    );

    bloc
      ..add(const WaterGlassAddEvent(0))
      ..add(const WaterGlassAddEvent(0));

    await states;
    expect(records.where((record) => record.level == Level.SEVERE).map((record) => record.message), ['Logging a glass failed', 'Logging a glass failed']);
  });

  test('quick taps on the goal add up, stop at the limits, and keep the glass size', () async {
    final bloc = await _loadedBloc();

    bloc
      ..add(const WaterGlassSizeChangeEvent(WaterGlassSize.ml500))
      ..add(const WaterGoalChangeEvent(100))
      ..add(const WaterGoalChangeEvent(100))
      ..add(const WaterGoalChangeEvent(100));
    await pumpEventQueue();
    expect(bloc.state.intake?.preferences, const WaterPreferencesEntity(glassSize: WaterGlassSize.ml500, goalMl: 2300));

    bloc
      ..add(const WaterGoalChangeEvent(-9000))
      ..add(const WaterGoalChangeEvent(-100));
    await pumpEventQueue();
    expect(bloc.state.intake?.preferences.goalMl, WaterPreferencesEntity.minGoalMl);
  });

  test('preferences that cannot be saved are reported, and what was shown stays', () async {
    final records = captureLogs();
    final bloc = await _loadedBloc();
    await database.customStatement('CREATE TRIGGER no_insert BEFORE INSERT ON settings BEGIN SELECT RAISE(ABORT, "full"); END');
    final states = expectLater(bloc.stream, emitsInOrder(const [WaterSaveErrorState(intake: _empty), WaterLoadedState(intake: _empty)]));

    bloc.add(const WaterGoalChangeEvent(100));

    await states;
    expect(records.where((record) => record.message == 'Saving the water preferences failed'), hasLength(1));
  });

  test('a failed read is logged once and shown until a later tick can read again', () async {
    final records = captureLogs();
    await database.customStatement('ALTER TABLE water_logs RENAME TO water_logs_away');
    final bloc = await _loadedBloc();
    clockRepository.tick(designNow.add(const Duration(minutes: 1)));
    await pumpEventQueue();
    expect(bloc.state, const WaterLoadErrorState());
    expect(records.where((record) => record.message == 'Water read failed'), hasLength(1));

    await database.customStatement('ALTER TABLE water_logs_away RENAME TO water_logs');
    clockRepository.tick(designNow.add(const Duration(minutes: 2)));
    await pumpEventQueue();
    expect(bloc.state, const WaterLoadedState(intake: _empty));
  });
}

Future<WaterBloc> _loadedBloc() async {
  final bloc = WaterBloc();
  addTearDown(bloc.close);
  await pumpEventQueue();
  return bloc;
}
