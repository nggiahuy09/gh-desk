import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/cache/gd_cache_store.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:logging/logging.dart';

import '../../../helpers/log_capture.dart';

const _key = 'weather.forecast';
const _ttl = Duration(minutes: 30);

final _fetchedAt = DateTime.utc(2026, 12, 9, 3);

Iterable<LogRecord> _cacheLogs(List<LogRecord> logs) => logs.where((record) => record.loggerName == 'Cache');

double _decodeTemperature(Object json) => ((json as Map<String, Object?>)['temperature']! as num).toDouble();

void main() {
  late GDDatabase database;
  late DateTime now;
  late GDCacheStore store;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    now = _fetchedAt;
    store = GDCacheStore(database.cacheItemsDao, () => now);
    addTearDown(database.close);
  });

  test('a key never written reads as null', () async {
    expect(await store.read(_key, _decodeTemperature), isNull);
  });

  test('an entry inside its TTL reads back fresh, with the fetch time from the clock', () async {
    await store.write(_key, {'temperature': 27.5}, _ttl);
    now = _fetchedAt.add(const Duration(minutes: 29, seconds: 59));

    expect(await store.read(_key, _decodeTemperature), GDCacheEntry(27.5, _fetchedAt, isStale: false));
  });

  test('an entry past its TTL still reads back, marked stale', () async {
    await store.write(_key, {'temperature': 27.5}, _ttl);

    now = _fetchedAt.add(_ttl);
    expect(await store.read(_key, _decodeTemperature), GDCacheEntry(27.5, _fetchedAt, isStale: true), reason: 'stale from the TTL boundary on');

    now = _fetchedAt.add(const Duration(days: 3));
    expect(await store.read(_key, _decodeTemperature), GDCacheEntry(27.5, _fetchedAt, isStale: true));
  });

  test('an entry fetched after the current time reads as stale, since the clock went back', () async {
    await store.write(_key, {'temperature': 27.5}, _ttl);
    now = _fetchedAt.subtract(const Duration(minutes: 1));

    expect((await store.read(_key, _decodeTemperature))?.isStale, isTrue);
  });

  test('writing again replaces the value and restarts the TTL', () async {
    await store.write(_key, {'temperature': 27.5}, _ttl);
    now = _fetchedAt.add(const Duration(hours: 1));
    await store.write(_key, {'temperature': 29.0}, _ttl);

    expect(await store.read(_key, _decodeTemperature), GDCacheEntry(29.0, now, isStale: false));
  });

  test('a TTL under one second is rejected and nothing is written', () async {
    for (final ttl in [Duration.zero, const Duration(milliseconds: 999), const Duration(seconds: -1)]) {
      await expectLater(store.write(_key, {'temperature': 27.5}, ttl), throwsArgumentError, reason: '$ttl');
    }

    expect(await store.read(_key, _decodeTemperature), isNull);
  });

  test('an entry the decoder cannot read is dropped and logged without its content', () async {
    final logs = captureLogs();
    await store.write(_key, {'city': 'Hà Nội'}, _ttl);

    expect(await store.read(_key, _decodeTemperature), isNull);
    expect(await database.cacheItemsDao.find(_key), isNull);
    expect(_cacheLogs(logs).single.level, Level.WARNING);
    expect(_cacheLogs(logs).single.message, isNot(contains('Hà Nội')));
  });

  test('an entry whose stored text is not JSON is dropped and logged without its content', () async {
    final logs = captureLogs();
    await database.customStatement("INSERT INTO cache_items (key, json, fetched_at, ttl_seconds) VALUES ('$_key', 'Hà Nội', '2026-12-09T03:00:00.000Z', 60)");

    expect(await store.read(_key, _decodeTemperature), isNull);
    expect(await database.cacheItemsDao.find(_key), isNull);
    expect(_cacheLogs(logs).single.level, Level.WARNING);
    expect(_cacheLogs(logs).single.message, isNot(contains('Hà Nội')));
    expect(_cacheLogs(logs).single.error, isNull);
  });

  test('dropping an unreadable entry keeps a fresh one written while it was being read', () async {
    await store.write(_key, {'city': 'Hà Nội'}, _ttl);

    final (read, _) = await (store.read(_key, _decodeTemperature), store.write(_key, {'temperature': 29.0}, _ttl)).wait;

    expect(read, anyOf(isNull, GDCacheEntry(29.0, _fetchedAt, isStale: false)));
    expect(await store.read(_key, _decodeTemperature), GDCacheEntry(29.0, _fetchedAt, isStale: false));
  });

  test('remove deletes the entry and reports whether it existed', () async {
    await store.write(_key, {'temperature': 27.5}, _ttl);

    expect(await store.remove(_key), isTrue);
    expect(await store.remove(_key), isFalse);
    expect(await store.read(_key, _decodeTemperature), isNull);
  });
}
