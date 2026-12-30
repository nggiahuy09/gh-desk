import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../di/di.dart';
import '../../domain/repositories/hotspot_repo.dart';
import '../datasources/hotspot_platform_datasrc.dart';

final class HotspotRepositoryImpl extends HotspotRepository with GDRepository {
  final HotspotPlatformDatasource _platform = getIt.get<HotspotPlatformDatasource>();

  static const _readInterval = Duration(seconds: 3);

  @override
  Future<Either<GDException, void>> setEnabled({required bool isEnabled}) => guard(() => _platform.setEnabled(isEnabled: isEnabled));

  @override
  Stream<Either<GDException, bool>> watchEnabled() => guardStream(_platform.watchEnabled(_readInterval));
}
