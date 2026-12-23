import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/water/domain/entities/water_intake_entity.dart';
import 'package:gh_deck/src/features/water/domain/entities/water_preferences_entity.dart';
import 'package:gh_deck/src/features/water/domain/repositories/water_repo.dart';

// The water drawn on the design canvas: five 250 ml glasses, the last one 58 minutes before 09:41.
final List<WaterLogEntity> designWaterLogs = [
  for (var id = 1; id <= 5; id++) WaterLogEntity(at: DateTime(2026, 12, 8, 3 + id, 43), id: id, ml: 250),
];

// Water logs in memory, sent on listen and after every change.
final class FakeWaterRepository extends WaterRepository {
  // Every read answers readFailure and every save saveFailure, when given.
  FakeWaterRepository({
    List<WaterLogEntity>? logs,
    WaterPreferencesEntity preferences = const WaterPreferencesEntity(),
    GDException? readFailure,
    GDException? saveFailure,
  }) : _logs = [...logs ?? designWaterLogs],
       _preferences = preferences,
       _readFailure = readFailure,
       _saveFailure = saveFailure;

  final _changes = StreamController<void>.broadcast();

  final List<WaterLogEntity> _logs;
  final GDException? _readFailure;

  WaterPreferencesEntity _preferences;
  GDException? _saveFailure;

  void recoverSaves() => _saveFailure = null;

  @override
  Future<Either<GDException, int>> add(int ml, DateTime at) async => _save(() {
    final id = _logs.fold(0, (last, log) => log.id > last ? log.id : last) + 1;
    _logs.add(WaterLogEntity(at: at, id: id, ml: ml));
    return id;
  });

  @override
  Future<Either<GDException, bool>> remove(int id) async => _save(() {
    final count = _logs.length;
    _logs.removeWhere((log) => log.id == id);
    return _logs.length < count;
  });

  @override
  Future<Either<GDException, void>> savePreferences(WaterPreferencesEntity preferences) async => _save(() => _preferences = preferences);

  @override
  Stream<Either<GDException, WaterLogEntity?>> watchLatest({required DateTime from, required DateTime to}) =>
      _watch(() => _logsIn(from, to).fold<WaterLogEntity?>(null, (latest, log) => latest == null || !log.at.isBefore(latest.at) ? log : latest));

  @override
  Stream<Either<GDException, WaterPreferencesEntity>> watchPreferences() => _watch(() => _preferences);

  @override
  Stream<Either<GDException, int>> watchTotalMl({required DateTime from, required DateTime to}) => _watch(() => _logsIn(from, to).fold(0, (total, log) => total + log.ml));

  Iterable<WaterLogEntity> _logsIn(DateTime from, DateTime to) => _logs.where((log) => !log.at.isBefore(from) && log.at.isBefore(to));

  Either<GDException, T> _save<T>(T Function() change) {
    final failure = _saveFailure;
    if (failure != null) return Left(failure);
    final result = change.call();
    _changes.add(null);
    return Right(result);
  }

  Stream<Either<GDException, T>> _watch<T>(T Function() read) async* {
    yield _read(read);
    yield* _changes.stream.map((_) => _read(read));
  }

  Either<GDException, T> _read<T>(T Function() read) {
    final failure = _readFailure;
    return failure == null ? Right(read.call()) : Left(failure);
  }
}

// What GDInjection provides to the WaterBloc on Home; reset after the test.
void registerWaterRepository([FakeWaterRepository? repository]) {
  getIt.registerSingleton<WaterRepository>(repository ?? FakeWaterRepository());
  addTearDown(getIt.reset);
}
