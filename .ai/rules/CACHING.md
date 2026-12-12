# Caching Guide

## Scope

GH Deck is offline-first: when the network is gone, a panel shows the last good data with an "updated at …" label instead of an error. This file owns the persistent API cache (`GDCacheStore`): what to cache, keys, TTL, and how stale data reaches the UI. Layer rules: `ARCHITECTURE.md`. The `cache_items` table: `CONTEXT.md` › Database.

## Quick Reference

- `GDCacheStore` (`lib/base/gateway/cache/gd_cache_store.dart`) keeps the last response per key in `cache_items`, with its fetch time and a TTL.
- `read(key, decode)` returns `GDCacheEntry<T>?`: `null` when nothing usable is stored, otherwise the value, `fetchedAt` and `isStale`. An expired entry is still returned, marked stale.
- `write(key, json, ttl)` stamps `fetchedAt` from the store's clock; the TTL is whole seconds, at least one.
- A feature's local datasource wraps the store; the repository decides the TTL and when stale data is good enough.

## What To Cache

Cache a response only when all of these hold:

1. It comes from outside the phone (Open-Meteo weather and AQI, data computed from a remote source).
2. A panel can still show it when it is minutes or hours old, with its age.
3. One value per key replaces the last one; the cache never accumulates history (history belongs in its own table).

Do not cache:

- Data already stored locally: settings, reminders, water and notification logs live in their own tables.
- Anything from a notification, the clipboard or the PC link: it holds private content and has its own table or none.
- Pairing keys, tokens or other secrets.

## Keys

- `{feature}.{resource}`, lowerCamelCase segments: `weather.forecast`, `weather.airQuality`. Declare the key as a constant in the local datasource that owns it.
- A key never holds the location, a city name or user content: keys appear in logs. Data for a different place replaces the old entry under the same key; the payload records which place it is for.

## Reading And Writing

- The datasource passes a decoder that builds the typed model from the JSON (`WeatherModel.fromJson(json as Map<String, Object?>)`), and writes the model's `toJson()`.
- An entry the decoder cannot read, or whose stored text is not JSON, is deleted, logged at `warning` with its key and error type, and read as `null`: a cache is disposable, and the next fetch writes a fresh one.
- `isStale` is true from `fetchedAt + ttl` on, and also when `fetchedAt` is later than now (the clock went back, so the age is unknown).
- Database errors are not caught by the store; the repository's `guard` turns them into a `Left`.

## Stale Data In The Repository

The repository owns the policy, typically:

1. Read the cache. An entry recorded for another place counts as nothing cached, fresh or stale. A fresh entry is returned without a network call.
2. Otherwise fetch. On success, write the cache and return the new value. A failed write is logged at `warning` (error type only) and the fetched value is still returned.
3. If the fetch fails with a `GDException` and a stale entry exists, return the stale value; the entity carries `fetchedAt` and `isStale` so the panel can show its age.
4. If the fetch fails and nothing is cached, return the failure as `Left`.

Pick the TTL from how often the source changes, not from how often the UI refreshes, then take a minute off when the refresh runs on a clock tick of the same length: an entry stamped just after one tick would otherwise still be fresh at the next, and every other refresh would be skipped. Log a served stale entry at `warning` only from the bloc, once (`LOGGING.md`).

| Key                  | TTL                                   | Same place                     |
| -------------------- | ------------------------------------- | ------------------------------ |
| `weather.forecast`   | refresh interval − 1 min (14, 29, 59) | both coordinates within 0.025° |
| `weather.airQuality` | 59 minutes                            | both coordinates within 0.025° |

The forecast TTL follows Settings › Weather and is read on every call, so a shorter interval applies at once to an entry cached under a longer one. An entry older than the TTL in force that is served because the fetch failed is marked stale.

0.025° is about 2.5 km: a device fix rounded to 0.01° that moves a step or two (Android's approximate location sits on a ~2 km grid that shifts over time) keeps the cache, another city does not. It is not a multiple of 0.01, so a floating-point gap such as 0.010000000000001563 between two rounded fixes never falls just outside it. `WeatherRepositoryImpl` holds these values.

## Testing

- Build the store over `GDDatabase(NativeDatabase.memory())` with a fixed clock: `GDCacheStore(database.cacheItemsDao, () => now)`.
- Cover fresh, exactly at the TTL, long expired, and an undecodable entry.
