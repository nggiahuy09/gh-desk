import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';

abstract class HotspotRepository {
  // Shows system Settings for about a second, then comes back; done once the hotspot is on or off.
  // GDHotspotAccessException while the accessibility service is off.
  Future<Either<GDException, void>> setEnabled({required bool isEnabled});

  // Read at once, every 3 s while the app shows and each time it shows again, so a switch made outside the app is seen too.
  // Every read is sent, changed or not; a failed one arrives as a Left and reading goes on.
  Stream<Either<GDException, bool>> watchEnabled();
}
