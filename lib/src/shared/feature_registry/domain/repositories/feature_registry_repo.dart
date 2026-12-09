import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';

abstract class FeatureRegistryRepository {
  // The stored switch per module id; an id the user never switched is absent.
  Stream<Either<GDException, Map<String, bool>>> watchEnabledFlags(List<String> ids);

  Future<Either<GDException, void>> setEnabled(String id, {required bool isEnabled});
}
