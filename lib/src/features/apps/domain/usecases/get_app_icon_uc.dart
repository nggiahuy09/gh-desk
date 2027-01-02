import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/installed_app_entity.dart';
import '../repositories/apps_repo.dart';

final class GetAppIconUseCase with GDUseCase<GetAppIconInput, Uint8List> {
  const GetAppIconUseCase(this._repository);

  final AppsRepository _repository;

  @override
  Future<Either<GDException, Uint8List>> execute(GetAppIconInput input) => _repository.getIcon(input.app, input.sizePx);
}

@immutable
final class GetAppIconInput {
  const GetAppIconInput(this.app, this.sizePx);

  final InstalledAppEntity app;
  final int sizePx;
}
