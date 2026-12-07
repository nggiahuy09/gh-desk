# Logging Guide

## Scope

GH Deck logs locally only (no server in phase 1). This file owns what to log, where, and what must never be logged. Setup lives in `lib/base/logging/` and `lib/base/bootstrap/`.

## Already Logged For You

- Framework errors (`FlutterError.onError`), uncaught platform errors and uncaught zone errors: `bootstrap.dart`, `SEVERE` (silent framework errors `WARNING`).
- Every Bloc/Cubit error (`addError`, exceptions thrown in handlers): `GDBlocObserver`, `SEVERE`, with the bloc type.

Do not add `try/catch` just to log these again.

## How To Log

- One named logger per class, as a private static field: `static final _log = Logger('Weather');`. The name is the feature or component, not the file.
- Levels: `fine` for flow detail useful only while debugging, `info` for lifecycle events (service started, device paired, module toggled), `warning` for recoverable problems (stale cache served, retrying BLE), `severe` for failures that change what the user sees.
- Pass the error and stack trace as arguments, never interpolated: `_log.severe('Forecast fetch failed', error, stackTrace)`.
- Release builds print `INFO` and above; debug builds print everything.

## Where To Log

- **Bloc level** for business failures: the bloc is the terminal handler of a `Left`, so it logs once when the failure blocks or degrades something the user sees.
- Repositories and use cases do not log a failure they return as `Left`; logging it there too would log it twice.
- Gateway clients (database, platform, BLE, background service) log their own lifecycle and connection events at `info`/`warning`.
- A `Left` that only hides an optional widget, or a validation error the user can see and fix, is not logged.

## Never Log

The repository is public and users share logs in issues:

- Notification titles, bodies or sender names; reminder text; clipboard or message content from the PC.
- Pairing keys, tokens, encryption keys, raw BLE payloads.
- Exact location. Log the weather city name only at `fine`.

Log ids, counts, lengths and types instead: `_log.info('Received ${events.length} notifications from ${packages.length} apps')`.
