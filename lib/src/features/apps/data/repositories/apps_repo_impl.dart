import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../base/gateway/platform/pigeon/apps_api.g.dart';
import '../../../../../di/di.dart';
import '../../domain/entities/installed_app_entity.dart';
import '../../domain/repositories/apps_repo.dart';
import '../datasources/apps_platform_datasrc.dart';

final class AppsRepositoryImpl extends AppsRepository with GDRepository {
  final AppsPlatformDatasource _platform = getIt.get<AppsPlatformDatasource>();

  @override
  Future<Either<GDException, List<InstalledAppEntity>>> getApps() => guard(() async => (await _platform.readApps()).map((app) => app.toDomain()).toList());

  @override
  Future<Either<GDException, Uint8List>> getIcon(InstalledAppEntity app, int sizePx) =>
      guard(() => _platform.readIcon(activityName: app.activityName, packageName: app.packageName, sizePx: sizePx));

  @override
  Future<Either<GDException, void>> open(InstalledAppEntity app) => guard(() => _platform.openApp(activityName: app.activityName, packageName: app.packageName));
}

extension on PlatformApp {
  InstalledAppEntity toDomain() {
    final trimmedLabel = label.trim();
    return InstalledAppEntity(activityName: activityName, label: trimmedLabel.isEmpty ? packageName : trimmedLabel, packageName: packageName);
  }
}
