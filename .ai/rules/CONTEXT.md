# Project Context

## Overview

GH Deck turns an old Android phone into an always-on desk display: clock, weather, battery, reminders, Claude quota estimate, phone notifications and data pushed from a PC over Bluetooth LE. Phase 1 is fully local, no server. Android first (OnePlus Ace 3, ColorOS), iOS later with fewer features. Landscape, always on; pure-black lock screen and ivory Settings; every feature is a module that can be switched off in Settings.

Clean Architecture with feature-driven modules and BLoC.

## Tech Stack

| Category           | Technology                                  | Status                            |
| ------------------ | ------------------------------------------- | --------------------------------- |
| Language/Framework | Dart 3, Flutter 3.35.6 (pinned in `.fvmrc`) | in use                            |
| State management   | flutter_bloc                                | in use                            |
| Routing            | go_router                                   | in use                            |
| Logging            | logging (`GDLogging`, `GDBlocObserver`)     | in use                            |
| Fonts              | google_fonts ^8.1.0, files bundled offline  | in use (8.2+ needs Flutter 3.38)  |
| Icons              | remixicon ^4.9.3 (`RemixIcons.*_line`)      | in use                            |
| Screen wakelock    | wakelock_plus ^1.4.0 (`GDDisplayService`)   | in use (1.5+ needs newer Flutter) |
| Localization       | flutter_localizations, intl ^0.20.2         | in use (intl pinned by the SDK)   |
| Lint               | very_good_analysis                          | in use                            |
| DI                 | get_it ^9.3.0 (`lib/di`)                    | in use                            |
| Either/Option      | fpdart ^1.2.0                               | in use                            |
| Equality           | equatable ^2.1.0, `with Equatable`          | in use (3.0 drops runtimeType ==) |
| Local DB           | drift ^2.31.0, drift_flutter ^0.2.8         | in use (newer need Dart 3.10)     |
| Code generation    | build_runner ^2.15.1, drift_dev ^2.31.0     | in use (newer need Dart 3.10)     |
| JSON models        | json_annotation, json_serializable ^6.14.1  | in use (6.15+ needs Dart 3.12)    |
| Native bridge      | pigeon ^26.3.4 (Kotlin; Swift later)        | in use (27+ needs Dart 3.10)      |
| On-device tests    | integration_test (SDK)                      | in use                            |
| Current time       | clock ^1.1.2, fake_async ^1.3.3 (dev)       | in use                            |
| HTTP               | dio ^5.11.0 (`GDApiClient`, Open-Meteo)     | in use                            |
| Location           | geolocator ^14.0.2 (coarse permission only) | in use (14.0.3+ needs Dart 3.10)  |
| Notifications      | flutter_local_notifications ^20.1.0         | in use (21+ needs Flutter 3.38)   |
| BLE                | flutter_blue_plus (phone is central)        | planned, ask first                |
| Background         | flutter_foreground_task ^9.2.2              | in use                            |

Every package not marked "in use" or "approved" needs the user's OK before it is added.

## Documentation Ownership

- `CONTEXT.md`: tech stack, entry points, folder map, plan path mapping.
- `ARCHITECTURE.md`: layer boundaries, data flow, code placement, DI.
- `STATE_MANAGEMENT.md`: bloc structure, state wiring, UI integration.
- `WIDGET_GUIDE.md`: widget constraints, data shaping before rendering.
- `LOGGING.md`: what, where and how to log.
- `LOCALIZATION.md`: ARB files, key naming, translation, date and number formats.
- `CACHING.md`: the persistent API cache, keys, TTL, stale data offline.
- `API_GUIDE.md`: the shared HTTP client, calling an endpoint, parsing responses, failure mapping.
- `CLAUDE.md`: workflow, conventions, constraints, validation.

## Entry Points

| Entry     | Path                                | Description                                                           |
| --------- | ----------------------------------- | --------------------------------------------------------------------- |
| Main      | `lib/main.dart`                     | `bootstrap(GHDeckApp.new)`                                            |
| Bootstrap | `lib/base/bootstrap/bootstrap.dart` | Guarded zone, global error hooks, logging, observer, DI, display mode |
| App       | `lib/app.dart`                      | `MaterialApp.router`, owns the `GoRouter`                             |
| Routes    | `lib/base/routes/router.dart`       | `GDRoutes` paths and `createRouter()`                                 |

## Folder Map

```
lib/
├── main.dart, app.dart
├── base/                  # App-wide contracts and infrastructure, no feature logic
│   ├── bootstrap/         # Zone, error hooks
│   ├── define/            # Constants, theme tokens, configs
│   ├── domain/            # GDException, GDUseCase/GDStreamUseCase, GDRepository (guard)
│   ├── extensions/        # Dart/bloc extensions (maybeAdd)
│   ├── gateway/           # Clients for external systems: database, cache, platform (Pigeon), ble, api, display, notification, foreground
│   ├── logging/           # GDLogging, GDBlocObserver
│   └── routes/            # GDRoutes, createRouter
├── di/                    # getIt (di.dart), GDInjection.inject() (injection.dart)
├── l10n/                  # app_en.arb / app_vi.arb, gen/ (gen-l10n output), gd_strings.dart (context.gdStrings), gd_formatters.dart (context.gdFormats)
└── src/
    ├── features/          # {feature}/[data|domain|presentation] or {group}/{shared,screen}/…
    └── shared/            # Cross-feature widgets, helpers, feature registry, app locale, permissions
test/                      # Mirrors lib/
drift_schemas/             # One JSON dump per database schema version, read by migration tests
integration_test/          # On-device tests, run with `fvm flutter test integration_test -d <device>`
pigeons/                   # Pigeon schemas, one API per file
tool/                      # pigeon.dart: regenerates every Pigeon API
```

## Database

- `GDDatabase` (`lib/base/gateway/database/gd_database.dart`) lists every table and DAO; tables live in `tables/`, DAOs in `daos/`. Generated files are committed: `*.g.dart`, and from schema v2 `gd_database.steps.dart` and `test/drift/**/generated/`.
- After changing a table or DAO: `fvm dart run build_runner build`. CI fails when generated code or the schema dump is stale.
- Changing the schema: bump `schemaVersion`, run `fvm dart run build_runner build`, then `fvm dart run drift_dev make-migrations` (writes `drift_schemas/`, the step-by-step migration helper and migration tests from v2 on), then write the step in `onUpgrade`.
- Creating the file and every upgrade run in one transaction with the version (`GDDatabase._migrate`), so a killed app or a full disk leaves the file as it was. Drift alone stores the version last, outside any transaction. The transaction reads the version again under the write lock, since the other engine may have migrated first, and a file still at version 0 is dropped and created anew: nothing was ever stored in it.
- Drift runs a failed query again each time a paused listener resumes. `asyncMap` pauses after every event, so on a watched stream it needs `.unpaused` before it (`lib/base/extensions/stream_extension.dart`); without it a database that cannot be opened makes the app loop until memory runs out.
- The UI's engine and the foreground service's engine each open their own connection to the same file (`GDDatabase.open`: WAL, 5 s busy timeout). In debug and profile builds on Android and Linux that wait ends after about 0.1 s, because SQLite counts its sleeps and the Dart profiler's signals cut each one short; keep write transactions short, and never test against the real wait. Drift streams do not see the other engine's writes, so code that must react to them reads again. A transaction that reads before it writes uses `GDDatabase.writeTransaction`, which takes the write lock first; a plain `transaction` fails at once with `database is locked` when the other engine writes after its read.
- Tests open `GDDatabase(NativeDatabase.memory())`; on Linux this needs the system `libsqlite3-dev`.
- `settings` stores one JSON value per key (`feature.<id>.enabled`, `app.locale`, `location.city`, `weather.preferences` with `unit` and `refreshMinutes`, `battery.alerts` with `isHotAlertOn`, `hotThresholdCelsius`, `isChargedAlertOn` and `chargeLimitPercent`, `battery.alerts.raised` with the names of the battery alerts raised and not yet ended, `reminders.seededTypes` with the built-in reminder types already added, `reminders.schedule` with each reminder's `anchor`, `dueAt` and, while snoozed, `snoozedUntil` in microseconds, by reminder id, `water.preferences` with `goalMl` and `glassMl`); read, watch, watchManyJson (undecoded text per key), write and remove go through `SettingsDao`. Each `read`/`watch` passes a decoder that builds the typed value (`List<String>.from(json as List<Object?>)`), because JSON lists and maps decode as `dynamic`.
- `reminders` (`RemindersDao`): built-in types have a null title (the UI shows the localized name); the rule is `interval` (`interval_minutes`) or `daily` (`daily_at_minute`); times of day are minutes after midnight, and active hours with from > to run past midnight. CHECK constraints reject any other combination.
- `reminder_logs` (`RemindersDao`): one row per firing; `outcome` (done, snoozed, skipped, missed) and `resolved_at` stay null until it is answered, and `resolveLog` changes only an unresolved log. Deleting a reminder deletes its logs.
- `water_logs` (`WaterLogsDao`): one row per glass (ml > 0). The daily goal and glass size are in `settings` under `water.preferences`.
- `notif_events` (`NotifEventsDao`): one row per phone notification, keyed by Android's `StatusBarNotification` key (`source_key`). A re-post with the same key replaces title, body and time and makes it unseen again. Holds message content: never log it, and never commit real notifications as fixtures.
- `cache_items` (`CacheItemsDao`): the last API response per key as JSON, with `fetched_at` and a TTL in whole seconds. Expired entries are kept so the UI can show stale data offline. Features read and write it through `GDCacheStore` (`lib/base/gateway/cache/`), which marks an entry stale; see `CACHING.md`.
- `settings.value` and `cache_items.json` share `JsonValueConverter`; the DAO returns the decoded JSON as `Object` and the datasource builds the typed value.
- `devices`, `usage_snapshots` and `pomodoro_logs` are added by the tasks that first use them (GHD-078, GHD-101, GHD-110), each with its own migration.
- DateTimes are stored as text with their own UTC offset. Drift's `where` comparisons already compare instants; `ORDER BY` sees the text, so order by `column.julianday`. Day ranges are `[from, to)`, computed by the caller in local time.
- Enums stored with `textEnum` are saved by name: renaming a value needs a migration.

## Platform Channels (Pigeon)

- One API per schema, `pigeons/{name}_api.dart`, each with its own `@ConfigurePigeon`:
  - Dart: `lib/base/gateway/platform/pigeon/{name}_api.g.dart`, `dartPackageName: 'gh_deck'`.
  - Kotlin: `android/app/src/main/kotlin/com/gh/deck/pigeon/{Name}Api.g.kt`, package `com.gh.deck.pigeon`, with `errorClassName: '{Name}ApiError'` and `fileSpecificClassNameComponent: '{Name}Api'` so files sharing the package do not clash.
  - Swift (`ios/Runner/{Name}Api.g.swift`) is added by the iOS task for that API. Until then a call on iOS fails with `PlatformException(channel-error)`.
- After editing a schema: `fvm dart run tool/pigeon.dart` (it first deletes old output, so a removed schema leaves nothing behind). The output is committed and never edited by hand; CI fails when it is stale.
- Generated Dart imports `package:meta`, which is not in `pubspec.yaml`: it resolves through Flutter's own dependency. Add it directly (asking first) if a Flutter upgrade stops providing it.
- Kotlin implementations live in `android/app/src/main/kotlin/com/gh/deck/{feature}/{Name}ApiImpl.kt`, registered in `MainActivity.configureFlutterEngine` and cleared in `cleanUpFlutterEngine`. That only covers the UI engine: an API called from an engine started without the activity (foreground service, boot receiver) must also be set up on that engine, or every call there fails with `channel-error`.
- Host errors reach Dart as `PlatformException`. Only a feature's `{feature}_platform_datasrc.dart` calls a generated API; the repository's `guard` turns errors into `Left`.
- A value the UI has to poll goes through `GDPoller` (`lib/base/gateway/platform/gd_poller.dart`), as battery and network do: it reads at once and then at the interval the caller gives, only while the app shows, and a read taking over 5 s becomes a stream error.
- Each API gets an on-device test in `integration_test/pigeon/`, skipped on platforms with no host side yet. `fvm flutter test` does not run them; the `Device tests` workflow runs them on an Android emulator when native, Pigeon or integration test files change.
- `PingApi` is the smoke test: the Kotlin side answers `pong`.
- `AppSettingsApi.openNotificationSettings()` opens the app's notification settings (Android 8+), or its App info page on older versions and on ROMs without that screen, for a notification permission only Settings can grant again.
- `BatteryApi.read()` returns a `PlatformBatterySnapshot` from Android's sticky `ACTION_BATTERY_CHANGED`, with no receiver left registered, so callers poll it. Level is the status bar's rounded-down percent and temperature is °C; either is null when the battery does not report it. `status` keeps Android's `notCharging` (plugged in but held, e.g. by an 80% charge limit) apart from `discharging`. `health` is Android's health condition (good, overheat, cold…), not the "maximum capacity" percent ColorOS Settings shows, which normal apps cannot read. `plug` is `other` for a charger Android has no constant for (an OEM fast charger counts as plugged in) and `unknown` only when nothing is reported. `chargeTimeRemainingMillis` is Android's own estimate until full (`computeChargeTimeRemaining`, Android 9+), asked only while charging and null otherwise or when it has none. `isPresent` is false on a device with no battery. With no broadcast yet it throws `BatteryApiError('unavailable')`. The `Device tests` workflow fakes the emulator battery with `dumpsys battery set` and `adb emu power health`, then runs `battery_api_test.dart` with `--dart-define=GD_BATTERY_FIXTURE=true` to check every mapped value.
- `NetworkApi` reads the phone's traffic. `readCounters()` gives the bytes since boot of each connected network by interface name (`TrafficStats`, nothing to grant) with the time they were asked for; the caller polls it, subtracts entries of the same name and divides by the time to get a speed. A network that comes or goes brings or takes its whole count, so never subtract sums. VPN tunnels and loopback are left out, since Android's own total counts them on top of the real network; Android 11 and older only give such totals, returned as `mobile` and `other`. Recent Android versions (seen on 16) answer from a cache up to 1 s old: read every second, the speed jumps between 0 and double, so poll every 2 s or slower. `readMobileUsage(from, to)` gives the mobile data Android itself recorded for every SIM (`NetworkStatsManager`), the numbers of Settings › Mobile data usage: it covers the time before the app was installed or while it was not running. Before Android 9 it throws `unavailable`, because Android would answer 0. Android keeps hourly totals and counts only part of the current hour for a range that ends inside it, so pass the next midnight or month start as the end, not now. To compare with Settings: it shows 1024-based units under decimal names (44,801,622 bytes read as 42.73 MB) and counts from the billing day, not the 1st.
- `readMobileUsage` needs usage access (`PACKAGE_USAGE_STATS`), which only the user can grant in system Settings; without it the call throws `PlatformException('usageAccessDenied')`, while the counters still work. `hasUsageAccess()` checks it and `openUsageAccessSettings()` opens the screen. The `Device tests` workflow grants it with `appops` and runs `network_api_test.dart` again with `--dart-define=GD_USAGE_ACCESS=true`. An emulator resumed from an old snapshot files new traffic under the snapshot's date, so cold boot it before comparing numbers.
- `HotspotApi` reads and switches the Wi-Fi hotspot. No normal app may switch it (Android 16's public `TetheringManager` asks for `TETHER_PRIVILEGED`), so `turnOn()` and `turnOff()` open the hotspot page of system Settings, `HotspotAccessibilityService` taps the first switch on it, and the app comes back once the state has changed (about 1 s on the Ace 3). The first switch is the hotspot on both AOSP and ColorOS, so nothing depends on the phone's language; a ROM with another order would need its own rule. The switch must be the first checkable control on the page and not show the wanted state yet; it is tapped once only, because a second tap on a slow switch would undo the first, and tapped back when the hotspot has not changed after 10 s, in case it was another setting.
- The user must switch the service on in Settings › Accessibility (`openControlAccessSettings()`, checked with `hasControlAccess()`). It sees the Settings app only while it switches: Android shows a service only the windows of its `packageNames`, which are the app itself the rest of the time. `isEnabled()` needs no access: Android 16+ answers through `TetheringManager`, older versions through the sticky `TETHER_STATE_CHANGED` broadcast, by interface name (`WIFI_AP_STATE_CHANGED` is no longer sticky since Android 12L, and also counts the local-only hotspots of other apps). Without an answer in 2 s it throws `stateUnknown`. Failures of a switch are `accessDenied`, `phoneLocked`, `busy`, `serviceNotRunning` (on, but not started within 3 s), `unavailable` (no hotspot page), `pageTimeout` (no switch on it within 6 s), `switchLocked` (Settings has disabled it, as Android 16 and older do with Data Saver on), `stateUnknown` and `notChanged`.
- Android switches the service off whenever the app is force-stopped, so access can go away without the user touching the switch; check it before each use.
- To test switching on a device: run `hotspot_api_test.dart` with `--dart-define=GD_HOTSPOT_ACCESS=true` and switch the service on once the app shows, since the test tool force-stops the app first. On an emulator, `adb shell settings put secure enabled_accessibility_services com.gh.deck/com.gh.deck.hotspot.HotspotAccessibilityService` switches it on; on your own phone do it by hand, since that command switches every other accessibility service off. The `Device tests` workflow only runs the part without access. `uiautomator dump` stops accessibility services while it runs, so do not use it during a switch.
- `KioskApi` is about GH Deck as the phone's launcher, so the Home button always comes back to it, also from system Settings. `MainActivity` has a HOME intent filter for that; only the user can choose the launcher: `openLauncherSettings()` opens Android's page for it (and for going back to another launcher), `isDefaultLauncher()` tells the result. It needs the HOME entry under `<queries>`: with the other launchers hidden, Android 11+ would name GH Deck even when it is not the launcher.
- Android runs the launcher in a task of its own, beside an app opened by its icon. So `MainActivity` closes an instance still open when a new one starts; otherwise two Flutter engines would run after the user has made GH Deck the launcher. Back at the root of the launcher does nothing, because Android would close the activity and start it again; opened as a normal app, or once another launcher is chosen, Back leaves as usual. The launch intent (notifications, the way back from the hotspot page) reaches the launcher's instance, checked on Android 17.
- Home pressed while GH Deck is the launcher also brings it back to the lock screen: `MainActivity.onNewIntent` sends the route `/` through Flutter's own navigation channel, which go_router takes as `go('/')`. A dialog open over the lock screen stays. The way back from the hotspot page uses the launch intent, so it does not do this.
- To try it on an emulator: `adb shell cmd role add-role-holder android.app.role.HOME com.gh.deck` (Android 10+), then run `kiosk_api_test.dart` with `--dart-define=GD_DEFAULT_LAUNCHER=true`. On your own phone choose it by hand in Settings.
- `AppsApi` lists the phone's apps and opens one. `readApps()` gives one entry per launcher icon, so an app can come twice with another `activityName`, sorted on the Kotlin side because Dart has no alphabetical order for Vietnamese. It needs the LAUNCHER entry under `<queries>`, without which Android 11+ hides most apps; apps of a work profile or cloned apps are not listed. `readIcon()` draws one icon as a PNG, apart from the list, so the list never waits for every icon. `openApp()` and `readIcon()` throw when the app was removed meanwhile.

## Notifications

- `GDNotificationService` (`lib/base/gateway/notification/`) posts local notifications through flutter_local_notifications. It sets the plugin up and creates every `GDNotificationChannel` on first use, not at startup; a failed set-up is tried again on the next call. Off Android (no Android plugin) it is unsupported: it posts nothing and reports notifications off.
- Channels: `alerts` (high importance) for warnings such as the battery ones. Android keeps the user's settings by channel id, so an id never changes once released. Channel names follow the phone language, since they show in Android's own settings; it is read through `PlatformDispatcher`, so the service also works in an engine with no widgets binding (a foreground service), and tests pass their own locales.
- Every notification the app posts is a `GDNotificationKind` with a fixed id and channel; a kind replaces only its own notification. A new notification gets a new value with the next free id, never a raw id at the call site.
- The status bar icon is `android/app/src/main/res/drawable/ic_notification.xml`; Android draws it white.
- The plugin needs core library desugaring (`isCoreLibraryDesugaringEnabled` and `desugar_jdk_libs` in `android/app/build.gradle.kts`). Its own manifest adds `POST_NOTIFICATIONS` and `VIBRATE`.
- `NotificationPermissionPlatformDatasource` is the permission gate's datasource for `PermissionKind.postNotifications`. Notifications that are off read as denied, and a request answers whether they are on afterwards (Android's own answer is only the runtime permission, still granted when the user switched the app's notifications off); a refused request reads as blocked, and so does every check after it until notifications are on again (kept in memory, so it resets when the app restarts), because Android shows its pop-up twice at most (never before Android 13) and the gate checks again right after each request. The guide then offers Settings.
- Tests fake the plugin with `FakeNotificationPlugin` (`test/helpers/fake_notification_plugin.dart`), which extends `AndroidFlutterLocalNotificationsPlugin`. On a device, Android drops a notification silently until `POST_NOTIFICATIONS` is granted; `integration_test/notification/` checks the channel either way.

## Foreground Service

- `GDForegroundService` (`lib/base/gateway/foreground/`) starts and stops the Android service and reports its status. It holds a CPU wake lock while it runs, because Dart timers stop while the phone sleeps with the screen off. For now only builds with `--dart-define=GHD_FOREGROUND_SMOKE_TEST=true` run it (`isForegroundServiceEnabled`); in any other build a service Android starts by itself stops at once. `start()` on a running service gives its notification the current text.
- The service runs `startGDForegroundTask` (`lib/base/bootstrap/foreground_bootstrap.dart`) in its own Flutter engine, with its own `getIt`, logging and database connection. Android restarts it after the process is killed, with no UI engine beside it.
- After a reboot it starts again by itself once the phone is unlocked (`autoRunOnBoot`; the plugin's manifest adds `RECEIVE_BOOT_COMPLETED` and the receiver, which ours sets to not exported so other apps cannot trigger it), unless it was stopped through `stop()` or its notification. Android skips this for an app the user force-stopped, and ColorOS needs Auto Launch allowed (keep-alive guide). After an app update it starts when the app is opened: `autoRunOnMyPackageReplaced` stays off, because the service and the UI could then migrate the database at the same time.
- The receiver and the UI can start it at the same moment, so two engines may run side by side for a short while. Whatever a job saves must be safe against that.
- The app does not ask for exact alarms. The scheduler runs on timers under the wake lock; the plugin sets an alarm only to bring back a service that was cut off, and Android makes that one exact while the app is exempt from battery optimization (keep-alive guide).
- Work inside it is a `GDForegroundJob`, listed in `startGDForegroundTask`. A job stores what it did before sending a message: messages reach the UI only while it is alive.

## Reminder Presets And Settings

- `ReminderRepositoryImpl` adds the built-in reminders on first use: water every 60 min and eye break every 20 min, stand up every 60 min (off), all between 08:00 and 22:00, and bedtime daily at 23:30. `reminders.seededTypes` remembers which were added, so a preset a later version brings is added once to an existing install and one that was deleted stays deleted. An install seeded before the presets were listed there (`reminders.defaultsSeeded`) keeps its water and eye break as they are.
- Settings › Reminders (`SettingsRemindersSectionWidget`, `ReminderSettingsBloc`) switches each reminder and changes its interval, active hours (off means all day) or daily time. `UpdateReminderUseCase` applies a change to the stored reminder, never to the copy on screen; the scheduler picks it up at its next minute check.

## Reminder Scheduler

- `ReminderSchedulerJob` (`lib/src/features/reminders/background/`) checks at the next due time and at every whole minute; the minute check picks up reminders saved by the UI and a changed clock or time zone.
- Each check runs `FireDueRemindersUseCase`: `ReminderSchedule.advance` (`domain/rules/`) decides what is due and when each reminder fires next, then the firings (`reminder_logs`) and the schedule (`reminders.schedule`) are saved in one transaction. A restarted service reads the schedule back, so intervals keep their cadence. The save goes through only if the stored schedule is still the one the check read, so two engines never fire the same reminder twice; otherwise the check runs again from the new schedule.
- A firing seen up to 5 minutes late still fires, unless the active hours have closed since; later than that it is skipped. Each check also looks back to the last one that succeeded, so a reminder saved just before its first time still fires after a failed check.
- Each firing is sent to the UI as a map with `event` = `ReminderSchedulerJob.firedEvent`, `logId`, `reminderId` and `firedAtMillis`. A UI that was not alive finds it in `reminder_logs` with no outcome.
- `ReminderCardBloc` holds the firing on screen. A message from the service (`GDForegroundService.watchMessages`, read by `ReminderForegroundDatasource`) only says that something fired: the bloc always reads the database, and does so again every minute, on every app resume and when the card's 2 minutes are over. Checks and taps run one at a time, and a tap carries its log id, so a second tap never answers the next reminder.
- A water reminder is answered with a glass (`AnswerWaterReminderUseCase`): the glass is logged, then the firing as done. If the answer cannot be saved the glass is taken back, because the card stays open for another try.
- `CheckFiredRemindersUseCase` gives the UI the firing to show: the oldest one still unanswered. A firing stays open for 2 minutes (`FiredReminderEntity.answerWindow`), then the next check logs it as missed, as it does one dated ahead by a clock that was set back.
- `AnswerReminderUseCase` logs done or skipped and `SnoozeReminderUseCase` logs snoozed; both answer false for a firing already answered or missed, whose first outcome stays.
- A snooze stores `snoozedUntil` (10 minutes on) in the schedule, in the transaction that logs it. The scheduler finds it at its next minute check and fires the reminder once more as a new log, even after the active hours have closed; the regular times do not move. A regular firing that comes first replaces it, and switching the reminder off drops it.

## Location

- `LocationRepository` (`lib/src/shared/location/`) gives the weather place: the city picked in Settings (`location.city` in `settings`, JSON name, latitude, longitude), or with none the phone's position. Removing the key goes back to the phone. `watchCity` sends each change, so Home and Settings › Weather update at once.
- Settings › Weather opens the city search (`GDRoutes.citySearch`, `lib/src/features/weather/presentation/views/`): Open-Meteo geocoding in the app language, searched 300 ms after the last key (`debounceRestartable` in `lib/src/shared/helpers/bloc/`), at least two characters; places with the same name and region show once.
- The phone's position is a low-power fix (15 s limit, then the last known fix), rounded to 0.01° (about 1 km) before it leaves the repository. It goes through Android's LocationManager (`forceLocationManager`), not Play services: on ColorOS China (the Ace 3) Play services location answers nothing and the request only times out, while the phone's own network provider answers at once. GPS places carry no city name: there is no reverse geocoding.
- Failures the panel acts on: `GDLocationPermissionException` (grant, or pick a city), `GDLocationServiceException` (location switched off), `GDLocationUnavailableException` (no fix and none known). `LocationPlatformDatasource` maps geolocator's exceptions to them.
- The manifest asks for `ACCESS_COARSE_LOCATION` only. `LocationPermissionPlatformDatasource` is the permission gate's datasource for `PermissionKind.location`. geolocator's own manifest adds a location foreground service that the app never starts.
- Tests fake the platform side with `FakeGeolocator` (`test/helpers/fake_geolocator.dart`), which extends `GeolocatorPlatform`.

## Battery

- `BatteryRepository.watchBattery()` (`lib/src/features/battery/`) polls `BatteryApi` through `BatteryPlatformDatasource`: at once, whenever the app shows again (focused or not), then every 5 s while charging and every 15 s otherwise (also after a failed read). It stops while the app is hidden or the listener pauses, drops a read still under way then, and does not start while the app is hidden. A read taking over 5 s becomes a stream error.
- It sends a value only when it changed, compared after errors become `Left`, so the same reading after a failure is sent again. Every watcher (the Home row, the alerts) shares one poll: a later watcher gets the latest reading at once, and once the last one cancels, the next starts afresh.
- `chargeState`: unplugged is always `discharging` (Android's status can stay `full` after unplugging); plugged in, or with no plug reported, Android's status decides.
- `fullAt` while charging: Android's estimate first, kept through reads without one until charging stops, else `BatteryChargeEstimator`, the rate between the moments each new percent was first read (at least two percents, rises from the last 20 minutes but always the last three). It starts again when charging stops or the level drops, and is rounded to the minute. At 100% there is none, even while Android still reports charging (topping up).
- `BatteryBloc` logs only the first failure of a run, since a platform with no battery API fails on every read.
- The Home battery row (`_BatteryRow` in `home_clock_panel_widget.dart`) colours only what needs a look (`HomeStatusLevel.fromBatteryCharge` / `fromBatteryTemperature`): the level warn at 30% or less and error at 15% or less while discharging, ok when full on the charger; the caption warn from 40 °C and error from 45 °C or on Android's overheat, judged on the rounded temperature shown. Otherwise it keeps the canvas's uncoloured look. Loading, a failed read and a device with no battery show `--%`, dimmed.
- Battery alerts (the `batteryAlerts` module, off by default, needs `postNotifications`): `BatteryAlertBloc`, provided by `HomePage` so it lives as long as Home, watches the battery and `battery.alerts` while the module is active, and `BatteryAlertTracker` (`domain/rules/`) decides what is new. Hot fires at the threshold (38/40/42/45 °C, default 40) or on Android's overheat, judged on the whole degrees Home shows, and again only after cooling 2 °C below it; charged fires when plugged in at the limit (80/90/100%, default 100), and again only after unplugging. Each alert switches on and off on its own in Settings › Battery, which also says to turn the module on and allow notifications while it does not run. What is raised is stored under `battery.alerts.raised`, so an app restart while a condition holds does not alert again; switching the module off (or losing the permission) clears it.
- Alerts post through `GDNotificationService` as `GDNotificationKind.batteryHot` / `batteryFull` on the Alerts channel, in the phone language. They run only while the app shows, since battery reads stop when it is hidden; the foreground service (GHD-031) will take them over.
- Tests fake the platform with `FakeBatteryApi` (`test/helpers/fake_battery_api.dart`), which extends the generated `BatteryApi`; `batterySnapshot()` builds a reading. `registerBatteryRepository()` (`test/helpers/fake_battery_repo.dart`) registers `FakeBatteryRepository` and `FakeBatteryAlertRepository`, which records the alerts posted and the preferences saved.

## Water

- `WatchTodayWaterUseCase` (`lib/src/features/water/`) gives the ml logged today with the goal and glass size. Nothing is deleted at midnight: the use case follows the minute clock and moves on to the new local day's logs, so older days stay for statistics. A changed system time or time zone moves the day too, at the next tick.
- A day is `[midnight, next calendar midnight)`, never 24 hours, so a day with a clock change is counted whole.
- `WaterRepository.add` returns the log id, which `remove` takes to undo that glass. The defaults are a 2000 ml goal and a 250 ml glass (150/250/500), changed in Settings › Reminders under the water reminder (goal 0.5–5.0 L, 0.1 L a tap); a stored value the app cannot use reads as the default. `UpdateWaterPreferencesUseCase` applies each change to the stored preferences and saves nothing when they cannot be read, so the defaults never replace them.
- `WaterBloc` logs a glass (`WaterGlassAddEvent`) and takes one back (`WaterGlassUndoEvent`). Undo removes `WaterIntakeEntity.latestLog`, today's most recent glass in the database, so it still works after a restart and never touches another day. A failed save shows as `WaterSaveErrorState`, for a listener only; the state before it follows at once.
- The Home water tile shows today's total and the litres left. A tap opens `WaterCardWidget` (`WaterCardWidget.show`), a dialog on Home's own `WaterBloc` with the progress ring, one button per `WaterGlassSize` (the chosen one filled) and undo; a failed save shows in the card.
- `WaterIntakeEntity.glasses` is the total in whole glasses of the chosen size, not the number of logs; `glassGoal` is rounded up.

## Network

- `NetworkRepository` (`lib/src/features/network/`) reads `NetworkApi` through `NetworkPlatformDatasource`. Nothing is stored: Android keeps the counts, also while the app is not running.
- `watchSpeed()` reads the counters every 2 s while the app shows and sends the average since the read before, download and upload in bits per second, all connected networks together. Only a network seen by both reads counts, and with no network the speed is 0. The differences are added up before checking the sign, because Android 11 and older can move bytes between `mobile` and `other`; a sum below 0 (a count that started again) sends nothing. A read less than 1.5 s after the last one (a quick hide and show) is left out, since Android may answer it from its cache, and two reads more than 10 s apart (the app was hidden) start afresh, so the first speed comes 2 s after the app shows. Each listener has its own poll.
- `WatchMobileDataUsageUseCase` gives the mobile data of today and of this month, download and upload together. The month starts on the 1st, so it differs from Android Settings when the billing day there is another one, which apps cannot read. It reads again at every minute tick and on every app resume, each time for the current day and month, so both start again at midnight by themselves and usage access granted in system Settings shows up on the way back.
- Without usage access the usage fails with `GDUsageAccessException`, before Android 9 with `GDUnknownException`; the speed works either way.
- `NetworkBloc` holds the latest speed and usage side by side, each updated on its own, so the usage shows before the first speed and one failing never hides the other. Only the first failure of a run is logged, and missing usage access never is: the user sees it and grants it.
- The Home network tile (`_NetworkTile` in `home_info_panel_widget.dart`) shows the download speed, the upload speed in its top right corner, and today's and this month's mobile data below. Until a part is known it shows `--` or says it is reading; missing usage access or a failed read says so in the caption. Amounts go through `GDFormatters.dataSize`, in the 1024-based units Android Settings uses.
- Tests register `FakeNetworkRepository` with `registerNetworkRepository()` (`test/helpers/fake_network_repo.dart`): 48.2 Mb/s down, 4.1 Mb/s up, 1.4 GB today and 38 GB this month until the test sends something else.

## Hotspot

- `HotspotRepository` (`lib/src/features/hotspot/`) reads and switches the Wi-Fi hotspot over `HotspotApi` through `HotspotPlatformDatasource`.
- `watchEnabled()` reads the state at once, every 3 s while the app shows and each time it shows again, because the hotspot can also be switched outside the app, for example from Quick Settings. It sends every read, changed or not, so a listener that has set its own state after a switch is put right by the next read.
- `setEnabled()` sends each code of `HotspotApi` as its own failure: `GDHotspotAccessException` (the accessibility service is off), `GDHotspotPhoneLockedException`, `GDHotspotSwitchLockedException` (Data Saver) and `GDHotspotUnavailableException`; `busy`, `notChanged`, `pageTimeout`, `serviceNotRunning` and `stateUnknown` are all `GDHotspotNotChangedException`, since the user can only try again. A reply that never comes ends after 40 s, longer than all the timeouts on the Kotlin side together.
- `HotspotBloc` holds the last state read; it becomes null (unknown) only after three failed reads in a row, so one slow read never shows an active hotspot as off. `HotspotSwitchEvent` shows `HotspotSwitchingState` until the switch is over and ignores further ones meanwhile. Missing access becomes `HotspotAccessMissingState`; any other failure becomes `HotspotSwitchErrorState` with its message.
- The Home button (`HomeHotspotActionWidget`) is filled while the hotspot is on. Off Android it is a disabled button and `HotspotBloc` never starts. Without access it opens the permission guide for `PermissionKind.hotspotControl`; other failures show in a snack bar. After a grant the user taps the button again: switching at once opened Settings while it was still closing, and on a slow emulator that ran out of time.
- The guide names the service as Android lists it, so `permissionHotspotControlLabel` in the ARB files and `hotspot_accessibility_label` in `strings.xml` must stay the same in each language.
- Tests register `FakeHotspotRepository` with `registerHotspotRepository()` (`test/helpers/fake_hotspot_repo.dart`): off until the test sends a read, and a switch waits for `finishSwitch()`.

## Apps

- `AppsRepository` (`lib/src/features/apps/`) reads the phone's apps through `AppsPlatformDatasource`: `getApps()` keeps the order of `AppsApi`, `getIcon()` reads one icon at the size asked, `open()` opens an app. Nothing is cached or watched, so an app installed or removed shows at the next `getApps()`. An app without a name shows its package name.
- The Home Apps button opens `AppsPage` (`GDRoutes.apps`); off Android it is disabled. The page reads the list when it opens and on every app resume. A later read that fails keeps the list showing.
- `AppsBloc` loads an icon when its cell first comes into view (`AppsIconLoadEvent`) and keeps it while the page is open. An app that does not open shows a message and the list is read again. The log never names an app.
- Tests register `FakeAppsRepository` with `registerAppsRepository()` (`test/helpers/fake_apps_repo.dart`); only a test that opens the page needs it.

## Launcher

- `LauncherRepository` (`lib/src/features/launcher/`) tells whether GH Deck is the phone's launcher and opens Android's page for choosing it, over `KioskApi` through `LauncherPlatformDatasource`.
- The Home button row in Settings › Display shows it ("Opens GH Deck" or "Opens another app") and a tap opens that page. The row asks `LauncherBloc` to check when it shows and on every app resume, since the choice is made outside the app. A failed check leaves the value empty and the row still works. Off Android there is no row.
- A test that opens Settings › Display registers a `LauncherPlatformDatasource` and the `LauncherRepository`; see `_registerLauncher` in `settings_page_test.dart`.

## Plan Path Mapping

The task plan was written before this layout. Read its paths as:

| Plan path                            | Path here                                                         |
| ------------------------------------ | ----------------------------------------------------------------- |
| `data/api/{name}/*`                  | `lib/base/gateway/api/` + feature `data/datasources/remote/`      |
| `core/theme/*`                       | `lib/base/define/theme/`                                          |
| `core/display/*`                     | `lib/base/gateway/display/`                                       |
| `core/layout/*`                      | `lib/src/shared/helpers/layout/`                                  |
| `core/result`, repository base       | `lib/base/domain/` (`GDException`, `GDUseCase`, `GDRepository`)   |
| `data/cache`, `CacheRepository`      | `lib/base/gateway/cache/` (`GDCacheStore`, `GDCacheEntry`)        |
| `core/features/*`                    | `lib/src/shared/feature_registry/`                                |
| `core/permissions/*`                 | `lib/src/shared/permissions/`                                     |
| `core/location/*`                    | `lib/src/shared/location/`                                        |
| `data/db/*`, tables, DAOs            | `lib/base/gateway/database/`; feature local datasources wrap DAOs |
| Pigeon APIs, Kotlin bridges          | `pigeons/` (schema), `lib/base/gateway/platform/` (Dart side)     |
| `services/*` (foreground, ble, sync) | `lib/base/gateway/{foreground,ble}/`                              |
| `services/scheduler/*`               | `lib/src/features/reminders/background/`                          |
| `protocol/*`                         | `lib/base/gateway/ble/protocol/`                                  |
| `app/shell/*`                        | `lib/src/features/shell/`                                         |
| `features/{name}/*`                  | `lib/src/features/{name}/`                                        |
| provider, `ProviderScope`            | Bloc/Cubit, `BlocProvider`                                        |

## When to Reference This File

Use it when starting a task, choosing a library, or locating where a plan item lives. For layer rules see `ARCHITECTURE.md`; for conventions see `CLAUDE.md`.
