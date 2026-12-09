import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../di/di.dart';
import '../../domain/repositories/feature_registry_repo.dart';
import '../datasources/feature_registry_local_datasrc.dart';

final class FeatureRegistryRepositoryImpl extends FeatureRegistryRepository with GDRepository {
  final FeatureRegistryLocalDatasource _local = getIt.get<FeatureRegistryLocalDatasource>();

  @override
  Stream<Either<GDException, Map<String, bool>>> watchEnabledFlags(List<String> ids) => guardStream(_local.watchEnabledFlags(ids));

  @override
  Future<Either<GDException, void>> setEnabled(String id, {required bool isEnabled}) => guard(() => _local.writeEnabled(id, isEnabled: isEnabled));
}
