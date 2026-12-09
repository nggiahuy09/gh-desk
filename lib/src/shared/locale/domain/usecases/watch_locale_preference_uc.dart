import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/locale_preference_enum.dart';
import '../repositories/locale_repo.dart';

final class WatchLocalePreferenceUseCase with GDStreamUseCase<void, LocalePreference> {
  const WatchLocalePreferenceUseCase(this._repository);

  final LocaleRepository _repository;

  @override
  Stream<Either<GDException, LocalePreference>> execute(void input) => _repository.watchPreference();
}
