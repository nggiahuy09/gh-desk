import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/keep_alive_status.dart';

abstract class KeepAliveRepository {
  Future<Either<GDException, KeepAliveStatus>> read();
  Future<Either<GDException, bool>> openAutoStartSettings();
  Future<Either<GDException, void>> openBatterySettings();
  Future<Either<GDException, void>> confirm(KeepAliveStep step, {required bool confirmed});
  Future<Either<GDException, void>> dismissIntro();
}
