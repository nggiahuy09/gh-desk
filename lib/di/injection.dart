import '../base/gateway/database/gd_database.dart';
import '../src/features/clock/data/datasources/clock_ticker_datasrc.dart';
import '../src/features/clock/data/repositories/clock_repo_impl.dart';
import '../src/features/clock/domain/repositories/clock_repo.dart';
import '../src/shared/feature_registry/data/datasources/feature_registry_local_datasrc.dart';
import '../src/shared/feature_registry/data/repositories/feature_registry_repo_impl.dart';
import '../src/shared/feature_registry/domain/entities/feature_registry.dart';
import '../src/shared/feature_registry/domain/repositories/feature_registry_repo.dart';
import '../src/shared/feature_registry/presentation/feature_pages.dart';
import '../src/shared/locale/data/datasources/locale_local_datasrc.dart';
import '../src/shared/locale/data/repositories/locale_repo_impl.dart';
import '../src/shared/locale/domain/repositories/locale_repo.dart';
import '../src/shared/permissions/data/datasources/permission_platform_datasrc.dart';
import '../src/shared/permissions/data/repositories/permission_repo_impl.dart';
import '../src/shared/permissions/domain/repositories/permission_repo.dart';
import 'di.dart';

abstract final class GDInjection {
  // Lazy singletons: the database file opens on its first query, not before runApp.
  static void inject() {
    getIt
      ..registerLazySingleton(GDDatabase.open, dispose: (database) => database.close())
      // Every feature's module, in the order Settings lists them.
      ..registerSingleton(FeatureRegistry(const []))
      // The lock-screen page of each module that has one, by module id.
      ..registerSingleton(FeaturePages(getIt.get<FeatureRegistry>(), const {}))
      ..registerLazySingleton(() => FeatureRegistryLocalDatasource(getIt.get<GDDatabase>().settingsDao))
      ..registerLazySingleton<FeatureRegistryRepository>(FeatureRegistryRepositoryImpl.new)
      ..registerLazySingleton(() => LocaleLocalDatasource(getIt.get<GDDatabase>().settingsDao))
      ..registerLazySingleton<LocaleRepository>(LocaleRepositoryImpl.new)
      // The platform side of each permission kind; a kind left out reads as unavailable.
      ..registerSingleton(const PermissionPlatformDatasources({}))
      ..registerLazySingleton<PermissionRepository>(PermissionRepositoryImpl.new)
      ..registerSingleton(const ClockTickerDatasource())
      ..registerLazySingleton<ClockRepository>(ClockRepositoryImpl.new);
  }
}
