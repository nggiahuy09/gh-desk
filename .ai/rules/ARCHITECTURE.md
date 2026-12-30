# Architecture Guide

## Scope

- This file owns layer boundaries, data flow, code placement and DI.
- Tech stack and folder map: `CONTEXT.md`. Naming, ordering, constraints: `CLAUDE.md`. Blocs: `STATE_MANAGEMENT.md`.

## Quick Reference

- Dependency direction: presentation → domain → data → external systems.
- Domain: immutable entities with equality; repositories return `Either<GDException, T>`; use cases `with GDUseCase<Input, Output>`.
- Data: repositories map models to entities; datasources talk to the database, platform channels, BLE or HTTP.
- Presentation: blocs handle events and emit states; no direct repository access.
- Module path: `lib/src/features/{feature}/[data|domain|presentation]/**`.
- Feature with several screens: `{group}/shared/[data|domain|presentation]` + `{group}/{screen}/[domain|presentation]`; never `data/`/`domain/` at the group root.

## Data Flow

1. A view dispatches an event to a bloc.
2. The bloc calls a use case with an input built from the event fields.
3. The use case calls a repository interface.
4. The repository implementation delegates to one or more datasources.
5. The datasource talks to the external system through a `lib/base/gateway/` client (Drift database, Pigeon API, BLE client, Dio).
6. The datasource returns models; the repository maps them to entities and returns `Either<GDException, T>`.
7. The bloc emits a success or failure state.

Streams (battery level, notifications, BLE telemetry, settings) follow the same path: the datasource exposes a `Stream<Model>`, the repository maps it to `Stream<Entity>` (errors become `GDException`), the bloc subscribes with `emit.forEach` (see `STATE_MANAGEMENT.md`).

## Layer Responsibilities

### Data Layer

**Repositories** (`data/repositories/`)

- Implement the domain interface; map models to entities (mapper beside the impl: `{feature}_repo_mapper.dart`).
- May coordinate several datasources but MUST NOT call other repositories.
- Catch everything at the boundary: impls mix in `GDRepository` and wrap each call in `guard(() async => …)` (or a stream in `guardStream`). A thrown `GDException` comes back as that `Left`, any other error as `Left(GDUnknownException(error, stackTrace))`. Nothing throws past a repository.
- Own domain-level caching (what to cache, staleness/TTL) through a local datasource over `GDCacheStore` (`CACHING.md`).

**Datasources** (`data/datasources/{local|remote|platform|ble}/`)

- One datasource per source type: `{feature}_local_datasrc.dart` wraps a Drift DAO, `{feature}_platform_datasrc.dart` wraps a Pigeon API, `{feature}_remote_datasrc.dart` wraps Dio, `{feature}_ble_datasrc.dart` wraps the BLE client.
- Return models, never entities. No business rules.
- If a category has a single file, keep it directly under `datasources/` instead of a sub-folder.

**Models** (`data/datasources/**/models/`)

- Data-layer classes for wire or storage shapes. Files declaring `@JsonSerializable` classes are named `*_model.dart`. Never hand-edit `.g.dart`.

### Domain Layer

**Entities** (`domain/entities/`): `@immutable final class … with Equatable`; no Flutter or data-layer imports (enum color/icon constants excepted, see `CLAUDE.md`).

**Repository interfaces** (`domain/repositories/`): `abstract class`, returning `Either<GDException, T>` or `Stream<…>`.

**Use cases** (`domain/usecases/`): one operation each, `with GDUseCase<Input, Output>` (a stream: `GDStreamUseCase`); call repositories only, never another use case.

**Failures** (`lib/base/domain/exceptions/gd_exception.dart`): `GDException` is sealed; add a `final` subtype in that file for each failure the UI tells apart, with its own `getMessage(GDLocalizations strings)` key (`LOCALIZATION.md`). Anything unrecognised is `GDUnknownException`.

### Presentation Layer

- **Blocs** (`presentation/blocs/`): event handlers call use cases and emit states.
- **Pages** (`presentation/views/*_page.dart`): provide the `BlocProvider` and pass route params; no UI logic.
- **Views** (`presentation/views/*_view.dart`): layout, `BlocBuilder`/`BlocListener`, navigation.
- **Widgets** (`presentation/widgets/`): feature widgets.

### Background Jobs

- Work a feature runs in the foreground service is a `GDForegroundJob` in `{feature}/background/{name}_job.dart`, listed in `startGDForegroundTask` (`CONTEXT.md` › Foreground Service). Like a bloc, it calls use cases only and is the terminal handler that logs a `Left`; it never imports `data/` or `presentation/`.

### Base and Shared

- `lib/base/` holds contracts and infrastructure every feature may use: domain base types, extensions, logging, routes, and `gateway/` clients (database, platform, ble, api, display, foreground). It never imports a feature, except `routes/router.dart` which imports pages and `bootstrap/`, which starts the app and the foreground service's jobs.
- `lib/src/shared/` holds cross-feature presentation code and services that are not a feature: shared widgets, helpers, the feature registry, permission gate.
- A gateway client is not a datasource: features wrap it in their own datasource.

## Dependency Injection

- `lib/di/di.dart`: `final GetIt getIt = GetIt.instance;`
- `lib/di/injection.dart`: `GDInjection.inject()` registers everything and runs in `bootstrap` before `runApp`. Split it into `lib/di/module/{gateways,repositories}_module.dart` once the list grows.
- Gateway clients with no abstraction are registered by concrete type as lazy singletons, with a `dispose` when they hold a resource: `getIt.registerLazySingleton(GDDatabase.open, dispose: (database) => database.close())`. Nothing opens before its first use.
- Datasources by concrete type, built in the factory from their gateway client (`getIt.registerLazySingleton(() => FeatureRegistryLocalDatasource(getIt.get<GDDatabase>().settingsDao))`); repositories by their abstract type (`getIt.registerLazySingleton<WeatherRepository>(WeatherRepositoryImpl.new)`).
- Blocs build use cases at field declaration from `getIt.get<AbstractRepo>()`; repository impls resolve datasources with `getIt.get<ConcreteDatasource>()` at field declaration.
- DI modules import each type directly, never through feature barrels. Concrete `*_repo_impl.dart` files are never exported from barrels.
- Tests register only what the class under test resolves (a datasource over `GDDatabase(NativeDatabase.memory())`) and call `getIt.reset()` in `tearDown`.

## Module Organization

```
lib/src/features/{feature}/
├── data/
│   ├── datasources/
│   │   ├── local/{feature}_local_datasrc.dart
│   │   ├── platform/{feature}_platform_datasrc.dart
│   │   └── remote/{feature}_remote_datasrc.dart, models/
│   └── repositories/{feature}_repo_impl.dart, {feature}_repo_mapper.dart
├── domain/
│   ├── entities/{feature}_entity.dart
│   ├── repositories/{feature}_repo.dart
│   ├── rules/{name}.dart            # pure Dart rule engines (alert thresholds), when a feature has one
│   └── usecases/{name}_uc.dart
├── background/{name}_job.dart       # foreground service work, when a feature has some
└── presentation/
    ├── blocs/{feature}_bloc.dart, _event.dart, _state.dart
    ├── views/{feature}_page.dart, {feature}_view.dart
    └── widgets/
```

Feature groups with several screens:

```
{group}/
├── shared/{data,domain,presentation}/   # used by more than one screen
├── {screen_a}/{domain/usecases,presentation}/
└── {screen_b}/{domain/usecases,presentation}/
```

- A one-screen feature, or a service with no screen, stays flat. It becomes a group when it gets a second screen.
- Never `data/` or `domain/` at the group root; never a `{name}_shared/` folder.
- A screen folder holds only the layers it owns.
- Blocs always live in `presentation/blocs/`; several independent blocs get one sub-folder each.
- Flutter widgets never go in `domain/`.
- `test/` mirrors `lib/`.

## Feature Modules

Every feature is switchable in Settings through the feature registry (`lib/src/shared/feature_registry/`). A feature that adds a page, a background job or a permission must register with it and stop cleanly when it is not active.

- Each feature declares one `FeatureModuleEntity(dependsOn: …, id: …, enabledByDefault: …, title: …, permissions: …)` and adds it to the `FeatureRegistry` list in `GDInjection`; `title` is a top-level function returning the feature's ARB string (`String _weatherTitle(GDLocalizations strings) => strings.weatherModuleTitle;`), so the declaration stays `const`. The list order is the Settings order. Ids are lowerCamelCase; a module may only depend on modules declared before it. `FeatureRegistry` throws `ArgumentError` otherwise, so a bad declaration fails at startup and in tests.
- The user's switch is stored as a bool under the settings key `feature.<id>.enabled`; a module never switched uses `enabledByDefault`.
- `WatchFeatureStatusesUseCase` emits a `FeatureStatusEntity` per module on every switch or permission change: `isEnabled` is the stored switch, `blockedBy` is the first dependency that is not active, `missingPermission` is the first needed permission not granted, and `isActive` is enabled, not blocked and missing nothing. Pages, services and permission requests follow `isActive`; Settings shows the stored switch with the missing permission and a grant button, so a module switched on before its permission was revoked can still be switched off.
- `SetFeatureEnabledUseCase` writes only that module's switch. Modules depending on it keep their own switch and stop or resume through `isActive`.
- Switching a module on is saved only once all its `permissions` are granted (switching off never asks): `SettingsModulesBloc` checks them first and otherwise opens the permission guide, then switches the module on when the guide reports a grant. A permission revoked later (seen on the next resume) stops the module through `isActive` without touching its switch. A failed permission check counts every needed permission as missing (logged as a warning), so modules that need none keep running.
- A stored flag that is not valid JSON or not a bool is left out with a warning, so only that module falls back to `enabledByDefault`; the datasource reads the raw text through `SettingsDao.watchManyJson` and decodes each key on its own.

## Lock-Screen Pages

The shell (`lib/src/features/shell/`, route `GDRoutes.home`) is the swipeable lock screen.

- Home is always the first page and is not a module: it holds the way into Settings, so it can never be switched off.
- Home stays alive while another page shows (`AutomaticKeepAliveClientMixin` in `HomePage`), so its clock keeps ticking and coming back never rebuilds it from a loading state. A module page is built again each time it comes into view unless it keeps itself alive the same way.
- A feature with a page adds `id: (context) => const WeatherPage()` to the `FeaturePages` map in `GDInjection`, keyed by its module id; `FeaturePages` throws `ArgumentError` for an id not in the registry. Its page shows after Home, in registry order, while the module is active, and goes away as soon as it is not (switched off, blocked by a dependency, or missing a permission).
- `ShellBloc` keeps the pages already showing when a status read fails, so a passing error never empties the lock screen.
- When pages before the one showing come or go, the shell stays on the same module's page; when that page itself goes away it shows Home.
- The page indicator shows once there is more than one page.
- `ReminderCardOverlayWidget` lies over the pager, so a fired reminder covers whichever lock-screen page is open; its `ReminderCardBloc` is provided by `ShellPage`. It does not cover a route opened on top, such as Settings. Its copy and icon per reminder come from `ReminderType`. A test that shows the shell also calls `registerReminderRepository()` (`test/helpers/fake_reminder_repo.dart`), which has nothing fired until the test calls `fire`.

## Permissions

`lib/src/shared/permissions/` is the permission gate every module asks through.

- `PermissionKind` lists the permissions modules can need, each with its ARB label, title and body; `PermissionStatus` is `granted`, `denied` (the system pop-up can ask), `blocked` (only system Settings can grant it) or `unavailable`.
- `PermissionRepository` checks, watches, requests and opens settings. `watch` checks again on every app resume and after each request, so a grant made in system Settings shows up when the user comes back.
- The platform side is one `PermissionPlatformDatasource` per kind, passed to `PermissionPlatformDatasources` in `GDInjection`. A kind with no datasource is `unavailable`, so a module needing it never runs. The task that first needs a permission adds its datasource (usually over a Pigeon API) and registers it there. `location` (geolocator), `postNotifications` (`GDNotificationService`) and `hotspotControl` (`HotspotApi`, the app's accessibility service) have one so far.
- `PermissionGuidePage` (route `GDRoutes.permissionGuideOf(kind)`) shows the steps for one kind and pops `true` once it is granted, `false` when the user leaves; opened directly it goes Home.

## Time

- Code reads the current time with `clock.now()` (`package:clock`), never `DateTime.now()`, so a test can run it in `fakeAsync` and move time across minutes, midnight or a changed system time.
- A clock on screen comes from `ClockBloc(precision: ClockPrecision.minute | second)` (`lib/src/features/clock/`), never a `Timer` in a widget. It sends the local time cut down to the precision on listen, on every app resume and at each boundary; each tick reads the time again, so drift or a changed system time is fixed by the next tick. A resume ticks at once because a timer can fire late after the phone sleeps with the screen off. Closing the bloc stops its timer and its lifecycle listener.
- A refresh that follows the clock watches `WatchClockUseCase` with `ClockPrecision.quarterHour`, as `WeatherBloc` does. A resume always ticks, even inside the boundary already sent, so a refresh also runs when the user comes back (for example after granting a permission).
- Home provides a minute `ClockBloc`, a `WeatherBloc`, a `BatteryBloc`, a `WaterBloc`, a `NetworkBloc`, a `HotspotBloc` and a `BatteryAlertBloc` (no screen; it posts battery alerts while its module is active) in `HomePage`. A test that shows Home (the shell, the app, leaving Settings or a permission guide) calls `registerClockRepository()` (`test/helpers/fake_clock_repo.dart`), `registerWeatherRepositories()` (`test/helpers/fake_weather_repo.dart`), `registerWaterRepository()` (`test/helpers/fake_water_repo.dart`), `registerNetworkRepository()` (`test/helpers/fake_network_repo.dart`), `registerHotspotRepository()` (`test/helpers/fake_hotspot_repo.dart`) and `registerBatteryRepository()` (`test/helpers/fake_battery_repo.dart`): the time stays at the canvas's 09:41 on Tuesday 8 December until the test sends a tick, the weather is the canvas's 27°, partly cloudy in Hà Nội, AQI 86, the water is the canvas's 1.25 of 2.0 L in five glasses, the network is the canvas's 48.2 Mb/s with 1.4 GB today and 38 GB this month, the hotspot is off, and the battery is the canvas's 62%, charging at 31 °C, full at about 11:05, with no alert posted (the test's registry has no Battery alerts module).

## Import Boundaries

- A file exported by a barrel must not import that barrel; import the specific files.
- `domain/` never imports `data/` or `presentation/`; `data/` never imports `presentation/`.
