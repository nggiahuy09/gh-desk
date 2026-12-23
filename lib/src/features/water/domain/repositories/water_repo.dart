import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/water_intake_entity.dart';
import '../entities/water_preferences_entity.dart';

abstract class WaterRepository {
  // Returns the new log's id, which undoes it through remove.
  Future<Either<GDException, int>> add(int ml, DateTime at);

  // False when the log is already gone.
  Future<Either<GDException, bool>> remove(int id);

  Future<Either<GDException, void>> savePreferences(WaterPreferencesEntity preferences);

  // The most recent glass from the start up to, not including, the end: now, then again on every change; null while there is none.
  Stream<Either<GDException, WaterLogEntity?>> watchLatest({required DateTime from, required DateTime to});

  // The stored preferences now, then again on every change; the defaults while nothing is stored.
  Stream<Either<GDException, WaterPreferencesEntity>> watchPreferences();

  // The ml logged from the start up to, not including, the end: now, then again on every change.
  Stream<Either<GDException, int>> watchTotalMl({required DateTime from, required DateTime to});
}
