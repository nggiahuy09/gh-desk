import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/feature_module_entity.dart';
import '../repositories/feature_registry_repo.dart';

// Stores only this module's switch: modules that depend on it keep theirs and follow through their status.
final class SetFeatureEnabledUseCase with GDUseCase<SetFeatureEnabledInput, void> {
  const SetFeatureEnabledUseCase(this._repository);

  final FeatureRegistryRepository _repository;

  @override
  Future<Either<GDException, void>> execute(SetFeatureEnabledInput input) => _repository.setEnabled(input.module.id, isEnabled: input.isEnabled);
}

@immutable
final class SetFeatureEnabledInput {
  const SetFeatureEnabledInput(this.module, {required this.isEnabled});

  final FeatureModuleEntity module;
  final bool isEnabled;
}
