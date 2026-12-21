import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../base/gateway/platform/pigeon/keep_alive_api.g.dart' as platform;
import '../../../../../di/di.dart';
import '../../domain/entities/keep_alive_status.dart';
import '../../domain/repositories/keep_alive_repo.dart';
import '../datasources/keep_alive_platform_datasrc.dart';

final class KeepAliveRepositoryImpl extends KeepAliveRepository with GDRepository {
  final KeepAlivePlatformDatasource _platform = getIt.get<KeepAlivePlatformDatasource>();

  @override
  Future<Either<GDException, KeepAliveStatus>> read() => guard(() async {
    final status = await _platform.read();
    return KeepAliveStatus(
      confirmedSteps: status.confirmedSteps.map(
        (step) => switch (step) {
          platform.KeepAliveStep.autoStart => KeepAliveStep.autoStart,
          platform.KeepAliveStep.backgroundActivity => KeepAliveStep.backgroundActivity,
          platform.KeepAliveStep.recentsLock => KeepAliveStep.recentsLock,
        },
      ),
      isBatteryExempt: status.isBatteryExempt,
      isColorOs: status.isColorOs,
      isIntroDismissed: status.isIntroDismissed,
    );
  });

  @override
  Future<Either<GDException, bool>> openAutoStartSettings() => guard(_platform.openAutoStartSettings);

  @override
  Future<Either<GDException, void>> openBatterySettings() => guard(_platform.openBatterySettings);

  @override
  Future<Either<GDException, void>> confirm(KeepAliveStep step, {required bool confirmed}) => guard(
    () => _platform.confirm(switch (step) {
      KeepAliveStep.autoStart => platform.KeepAliveStep.autoStart,
      KeepAliveStep.backgroundActivity => platform.KeepAliveStep.backgroundActivity,
      KeepAliveStep.recentsLock => platform.KeepAliveStep.recentsLock,
    }, confirmed: confirmed),
  );

  @override
  Future<Either<GDException, void>> dismissIntro() => guard(_platform.dismissIntro);
}
