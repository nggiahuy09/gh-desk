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

const _defaults = Right<GDException, WaterPreferencesEntity>(WaterPreferencesEntity());

final _from = DateTime(2026, 12, 8);
final _to = DateTime(2026, 12, 9);

void main() {
  late GDDatabase database;
  late WaterRepository repository;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    getIt.registerSingleton(WaterLocalDatasource(database));
    repository = WaterRepositoryImpl();
  });

  tearDown(() async {
    await getIt.reset();
    await database.close();
  });

  Future<int?> total() async => (await repository.watchTotalMl(from: _from, to: _to).first).getRight().toNullable();

  test('a glass is counted until it is removed through its id, once', () async {
    final id = (await repository.add(250, DateTime(2026, 12, 8, 9))).getRight().toNullable()!;
    await repository.add(150, DateTime(2026, 12, 8, 10));
    expect(await total(), 400);

    expect(await repository.remove(id), const Right<GDException, bool>(true));
    expect(await total(), 150);
    expect(await repository.remove(id), const Right<GDException, bool>(false));
  });

  test('the latest glass comes with its id, time and size, and none when nothing is logged', () async {
    final at = DateTime(2026, 12, 8, 9);
    expect(await repository.watchLatest(from: _from, to: _to).first, const Right<GDException, WaterLogEntity?>(null));

    final id = (await repository.add(250, at)).getRight().toNullable()!;

    expect(await repository.watchLatest(from: _from, to: _to).first, Right<GDException, WaterLogEntity?>(WaterLogEntity(at: at, id: id, ml: 250)));
  });

  test('a glass of 0 ml or less is a failure and is not logged', () async {
    for (final ml in [0, -250]) {
      expect((await repository.add(ml, _from)).isLeft(), isTrue, reason: '$ml ml');
    }
    expect(await total(), 0);
  });

  group('preferences', () {
    test('are a 2 L goal and a 250 ml glass while nothing is stored', () async {
      expect(await repository.watchPreferences().first, _defaults);
      expect((_defaults.value.glassSize, _defaults.value.goalMl), (WaterGlassSize.ml250, 2000));
    });

    test('a save is stored under water.preferences and sent to watchers', () async {
      const preferences = WaterPreferencesEntity(glassSize: WaterGlassSize.ml500, goalMl: 2500);
      final watched = expectLater(repository.watchPreferences(), emitsThrough(const Right<GDException, WaterPreferencesEntity>(preferences)));

      expect(await repository.savePreferences(preferences), const Right<GDException, void>(null));
      await watched;
      expect(await database.settingsDao.read('water.preferences', (json) => json), {'glassMl': 500, 'goalMl': 2500});
    });

    test('a stored value it cannot use gives the defaults', () async {
      for (final json in <Object>[
        'not a map',
        {'goalMl': 'a lot'},
        {'glassMl': 333, 'goalMl': 0},
        {'goalMl': -500},
      ]) {
        await database.settingsDao.write('water.preferences', json);
        expect(await repository.watchPreferences().first, _defaults, reason: '$json');
      }
    });
  });
}
