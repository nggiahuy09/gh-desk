import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../repositories/hotspot_repo.dart';

final class SetHotspotEnabledUseCase with GDUseCase<bool, void> {
  const SetHotspotEnabledUseCase(this._repository);

  final HotspotRepository _repository;

  @override
  Future<Either<GDException, void>> execute(bool input) => _repository.setEnabled(isEnabled: input);
}
