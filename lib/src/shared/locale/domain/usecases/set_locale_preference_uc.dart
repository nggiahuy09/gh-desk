import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/locale_preference_enum.dart';
import '../repositories/locale_repo.dart';

final class SetLocalePreferenceUseCase with GDUseCase<LocalePreference, void> {
  const SetLocalePreferenceUseCase(this._repository);

  final LocaleRepository _repository;

  @override
  Future<Either<GDException, void>> execute(LocalePreference input) => _repository.setPreference(input);
}
