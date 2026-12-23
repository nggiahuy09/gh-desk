import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../di/di.dart';
import '../../domain/entities/water_intake_entity.dart';
import '../../domain/entities/water_preferences_entity.dart';
import '../../domain/repositories/water_repo.dart';
import '../datasources/local/water_local_datasrc.dart';
import 'water_repo_mapper.dart';

final class WaterRepositoryImpl extends WaterRepository with GDRepository {
  final WaterLocalDatasource _local = getIt.get<WaterLocalDatasource>();

  @override
  Future<Either<GDException, int>> add(int ml, DateTime at) => guard(() => _local.add(ml, at));

  @override
  Future<Either<GDException, bool>> remove(int id) => guard(() => _local.remove(id));

  @override
  Future<Either<GDException, void>> savePreferences(WaterPreferencesEntity preferences) => guard(() async {
    await _local.writePreferences(preferences.toModel());
  });

  @override
  Stream<Either<GDException, WaterLogEntity?>> watchLatest({required DateTime from, required DateTime to}) =>
      guardStream(_local.watchLatest(from: from, to: to).map((row) => row?.toDomain()));

  @override
  Stream<Either<GDException, WaterPreferencesEntity>> watchPreferences() => guardStream(_local.watchPreferences().map((model) => model.toDomain()));

  @override
  Stream<Either<GDException, int>> watchTotalMl({required DateTime from, required DateTime to}) => guardStream(_local.watchTotalMl(from: from, to: to));
}
