import 'package:clock/clock.dart';
import 'package:geolocator/geolocator.dart';

import '../base/gateway/api/gd_api_client.dart';
import '../base/gateway/cache/gd_cache_store.dart';
import '../base/gateway/database/gd_database.dart';
import '../base/gateway/foreground/gd_foreground_service.dart';
import '../base/gateway/notification/gd_notification_service.dart';
import '../base/gateway/platform/pigeon/app_settings_api.g.dart';
import '../base/gateway/platform/pigeon/apps_api.g.dart';
import '../base/gateway/platform/pigeon/battery_api.g.dart';
import '../base/gateway/platform/pigeon/hotspot_api.g.dart';
import '../base/gateway/platform/pigeon/kiosk_api.g.dart';
import '../base/gateway/platform/pigeon/network_api.g.dart';
import '../src/features/apps/data/datasources/apps_platform_datasrc.dart';
import '../src/features/apps/data/repositories/apps_repo_impl.dart';
import '../src/features/apps/domain/repositories/apps_repo.dart';
import '../src/features/battery/data/datasources/local/battery_alert_settings_local_datasrc.dart';
import '../src/features/battery/data/datasources/platform/battery_alert_notification_datasrc.dart';
import '../src/features/battery/data/datasources/platform/battery_platform_datasrc.dart';
import '../src/features/battery/data/repositories/battery_alert_repo_impl.dart';
import '../src/features/battery/data/repositories/battery_repo_impl.dart';
import '../src/features/battery/domain/entities/battery_alerts_module.dart';
import '../src/features/battery/domain/repositories/battery_alert_repo.dart';
import '../src/features/battery/domain/repositories/battery_repo.dart';
import '../src/features/clock/data/datasources/clock_ticker_datasrc.dart';
import '../src/features/clock/data/repositories/clock_repo_impl.dart';
import '../src/features/clock/domain/repositories/clock_repo.dart';
import '../src/features/hotspot/data/datasources/hotspot_platform_datasrc.dart';
import '../src/features/hotspot/data/repositories/hotspot_repo_impl.dart';
import '../src/features/hotspot/domain/repositories/hotspot_repo.dart';
import '../src/features/launcher/data/datasources/launcher_platform_datasrc.dart';
import '../src/features/launcher/data/repositories/launcher_repo_impl.dart';
import '../src/features/launcher/domain/repositories/launcher_repo.dart';
import '../src/features/network/data/datasources/network_platform_datasrc.dart';
import '../src/features/network/data/repositories/network_repo_impl.dart';
import '../src/features/network/domain/repositories/network_repo.dart';
import '../src/features/onboarding/data/datasources/keep_alive_platform_datasrc.dart';
import '../src/features/onboarding/data/repositories/keep_alive_repo_impl.dart';
import '../src/features/onboarding/domain/repositories/keep_alive_repo.dart';
import '../src/features/reminders/data/datasources/reminder_foreground_datasrc.dart';
import '../src/features/reminders/data/datasources/reminder_local_datasrc.dart';
import '../src/features/reminders/data/repositories/reminder_repo_impl.dart';
import '../src/features/reminders/domain/repositories/reminder_repo.dart';
import '../src/features/water/data/datasources/local/water_local_datasrc.dart';
import '../src/features/water/data/repositories/water_repo_impl.dart';
import '../src/features/water/domain/repositories/water_repo.dart';
import '../src/features/weather/data/datasources/local/weather_local_datasrc.dart';
import '../src/features/weather/data/datasources/local/weather_settings_local_datasrc.dart';
import '../src/features/weather/data/datasources/remote/weather_remote_datasrc.dart';
import '../src/features/weather/data/repositories/weather_repo_impl.dart';
import '../src/features/weather/domain/repositories/weather_repo.dart';
import '../src/shared/feature_registry/data/datasources/feature_registry_local_datasrc.dart';
import '../src/shared/feature_registry/data/repositories/feature_registry_repo_impl.dart';
import '../src/shared/feature_registry/domain/entities/feature_registry.dart';
import '../src/shared/feature_registry/domain/repositories/feature_registry_repo.dart';
import '../src/shared/feature_registry/presentation/feature_pages.dart';
import '../src/shared/locale/data/datasources/locale_local_datasrc.dart';
import '../src/shared/locale/data/repositories/locale_repo_impl.dart';
import '../src/shared/locale/domain/repositories/locale_repo.dart';
import '../src/shared/location/data/datasources/local/location_local_datasrc.dart';
import '../src/shared/location/data/datasources/location_platform_datasrc.dart';
import '../src/shared/location/data/repositories/location_repo_impl.dart';
import '../src/shared/location/domain/repositories/location_repo.dart';
import '../src/shared/permissions/data/datasources/hotspot_control_permission_platform_datasrc.dart';
import '../src/shared/permissions/data/datasources/location_permission_platform_datasrc.dart';
import '../src/shared/permissions/data/datasources/notification_permission_platform_datasrc.dart';
import '../src/shared/permissions/data/datasources/permission_platform_datasrc.dart';
import '../src/shared/permissions/data/repositories/permission_repo_impl.dart';
import '../src/shared/permissions/domain/entities/permission_kind_enum.dart';
import '../src/shared/permissions/domain/repositories/permission_repo.dart';
import 'di.dart';

abstract final class GDInjection {
  // Lazy singletons: the database file opens on its first query, not before runApp.
  static void inject() {
    getIt
      ..registerLazySingleton(GDDatabase.open, dispose: (database) => database.close())
      ..registerLazySingleton(GDApiClient.create)
      // Reads the time per call, so it follows a clock swapped in by withClock.
      ..registerLazySingleton(() => GDCacheStore(getIt.get<GDDatabase>().cacheItemsDao, () => clock.now()))
      // Every feature's module, in the order Settings lists them.
      ..registerSingleton(FeatureRegistry(const [batteryAlertsModule]))
      // The lock-screen page of each module that has one, by module id.
      ..registerSingleton(FeaturePages(getIt.get<FeatureRegistry>(), const {}))
      ..registerLazySingleton(() => FeatureRegistryLocalDatasource(getIt.get<GDDatabase>().settingsDao))
      ..registerLazySingleton<FeatureRegistryRepository>(FeatureRegistryRepositoryImpl.new)
      ..registerLazySingleton(() => LocaleLocalDatasource(getIt.get<GDDatabase>().settingsDao))
      ..registerLazySingleton<LocaleRepository>(LocaleRepositoryImpl.new)
      ..registerLazySingleton(GDNotificationService.create)
      // The platform side of each permission kind; a kind left out reads as unavailable.
      ..registerLazySingleton(
        () => PermissionPlatformDatasources({
          PermissionKind.location: LocationPermissionPlatformDatasource(GeolocatorPlatform.instance),
          PermissionKind.postNotifications: NotificationPermissionPlatformDatasource(AppSettingsApi(), getIt.get<GDNotificationService>()),
          PermissionKind.hotspotControl: HotspotControlPermissionPlatformDatasource(HotspotApi()),
        }),
      )
      ..registerLazySingleton<PermissionRepository>(PermissionRepositoryImpl.new)
      ..registerSingleton(const ClockTickerDatasource())
      ..registerLazySingleton<ClockRepository>(ClockRepositoryImpl.new)
      ..registerLazySingleton(() => LocationLocalDatasource(getIt.get<GDDatabase>().settingsDao))
      ..registerLazySingleton(() => LocationPlatformDatasource(GeolocatorPlatform.instance))
      ..registerLazySingleton<LocationRepository>(LocationRepositoryImpl.new)
      ..registerLazySingleton(() => WeatherLocalDatasource(getIt.get<GDCacheStore>()))
      ..registerLazySingleton(() => WeatherSettingsLocalDatasource(getIt.get<GDDatabase>().settingsDao))
      ..registerLazySingleton(() => WeatherRemoteDatasource(getIt.get<GDApiClient>()))
      ..registerLazySingleton<WeatherRepository>(WeatherRepositoryImpl.new)
      ..registerLazySingleton(() => BatteryPlatformDatasource(BatteryApi()))
      ..registerLazySingleton<BatteryRepository>(BatteryRepositoryImpl.new)
      ..registerLazySingleton(() => BatteryAlertSettingsLocalDatasource(getIt.get<GDDatabase>().settingsDao))
      ..registerLazySingleton(() => BatteryAlertNotificationDatasource(getIt.get<GDNotificationService>()))
      ..registerLazySingleton<BatteryAlertRepository>(BatteryAlertRepositoryImpl.new)
      ..registerLazySingleton(() => NetworkPlatformDatasource(NetworkApi()))
      ..registerLazySingleton<NetworkRepository>(NetworkRepositoryImpl.new)
      ..registerLazySingleton(() => HotspotPlatformDatasource(HotspotApi()))
      ..registerLazySingleton<HotspotRepository>(HotspotRepositoryImpl.new)
      ..registerLazySingleton(() => AppsPlatformDatasource(AppsApi()))
      ..registerLazySingleton<AppsRepository>(AppsRepositoryImpl.new)
      ..registerLazySingleton(() => LauncherPlatformDatasource(KioskApi()))
      ..registerLazySingleton<LauncherRepository>(LauncherRepositoryImpl.new)
      ..registerLazySingleton(KeepAlivePlatformDatasource.new)
      ..registerLazySingleton<KeepAliveRepository>(KeepAliveRepositoryImpl.new)
      ..registerLazySingleton(() => ReminderForegroundDatasource(GDForegroundService().watchMessages()))
      ..registerLazySingleton(() => ReminderLocalDatasource(getIt.get<GDDatabase>()))
      ..registerLazySingleton<ReminderRepository>(ReminderRepositoryImpl.new)
      ..registerLazySingleton(() => WaterLocalDatasource(getIt.get<GDDatabase>()))
      ..registerLazySingleton<WaterRepository>(WaterRepositoryImpl.new);
  }
}
