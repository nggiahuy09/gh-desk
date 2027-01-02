import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';

abstract class LauncherRepository {
  // Whether GH Deck is the phone's launcher, which the Home button opens.
  Future<Either<GDException, bool>> isDefault();

  // Opens Android's page for choosing the launcher; only the user can choose it.
  Future<Either<GDException, void>> openSettings();
}
