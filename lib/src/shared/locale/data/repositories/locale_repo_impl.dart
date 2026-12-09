import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../di/di.dart';
import '../../domain/entities/locale_preference_enum.dart';
import '../../domain/repositories/locale_repo.dart';
import '../datasources/locale_local_datasrc.dart';

final class LocaleRepositoryImpl extends LocaleRepository with GDRepository {
  final LocaleLocalDatasource _local = getIt.get<LocaleLocalDatasource>();

  @override
  Stream<Either<GDException, LocalePreference>> watchPreference() => guardStream(_local.watchLanguageCode().map(LocalePreference.fromLanguageCode));

  @override
  Future<Either<GDException, void>> setPreference(LocalePreference preference) => guard(() => _local.writeLanguageCode(preference.languageCode));
}
