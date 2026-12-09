import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/locale_preference_enum.dart';

abstract class LocaleRepository {
  // The stored preference now, then again on every change.
  Stream<Either<GDException, LocalePreference>> watchPreference();

  Future<Either<GDException, void>> setPreference(LocalePreference preference);
}
