import 'package:drift/drift.dart' show InvalidDataException;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/daos/cache_items_dao.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';

const _key = 'weather.forecast';

final _fetchedAt = DateTime.utc(2026, 12, 9, 3);

void main() {
  late GDDatabase database;
  late CacheItemsDao dao;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    dao = database.cacheItemsDao;
    addTearDown(database.close);
  });

  test('a key never written reads as null', () async {
    expect(await dao.find(_key), isNull);
  });

  test('an entry reads back with its JSON, fetch time and TTL', () async {
    const json = {
      'temperature': 27.5,
      'hourly': [26, 27, 28],
      'city': 'Hà Nội',
    };

    await dao.write(key: _key, json: json, fetchedAt: _fetchedAt, ttl: const Duration(minutes: 30));

    final row = await dao.find(_key);
    expect(row?.json, json);
    expect(row?.fetchedAt, _fetchedAt);
    expect(row?.ttl, const Duration(minutes: 30));
  });

  test('writing an existing key replaces the entry without adding a row', () async {
    await dao.write(key: _key, json: {'temperature': 27.5}, fetchedAt: _fetchedAt, ttl: const Duration(minutes: 30));
    await dao.write(key: _key, json: {'temperature': 29.0}, fetchedAt: _fetchedAt.add(const Duration(hours: 1)), ttl: const Duration(hours: 1));

    final row = await dao.find(_key);
    expect(row?.json, {'temperature': 29.0});
    expect(row?.fetchedAt, _fetchedAt.add(const Duration(hours: 1)));
    expect(row?.ttl, const Duration(hours: 1));
    expect(await database.select(database.cacheItemsTable).get(), hasLength(1));
  });

  test('an entry past its TTL is still read, so the caller can show it as stale', () async {
    await dao.write(key: _key, json: {'temperature': 27.5}, fetchedAt: DateTime.utc(2020), ttl: const Duration(minutes: 30));

    expect((await dao.find(_key))?.json, {'temperature': 27.5});
  });

  test('a TTL keeps whole seconds only, and under one second is rejected', () async {
    await dao.write(key: _key, json: true, fetchedAt: _fetchedAt, ttl: const Duration(seconds: 90, milliseconds: 900));
    expect((await dao.find(_key))?.ttl, const Duration(seconds: 90));

    for (final ttl in [Duration.zero, const Duration(milliseconds: 999), const Duration(seconds: -1)]) {
      await expectLater(
        dao.write(key: 'other', json: true, fetchedAt: _fetchedAt, ttl: ttl),
        throwsA(predicate<Object>((error) => error.toString().contains('CHECK constraint failed'))),
        reason: '$ttl',
      );
    }
  });

  test('remove deletes only that key and reports whether it existed', () async {
    await dao.write(key: _key, json: true, fetchedAt: _fetchedAt, ttl: const Duration(minutes: 30));
    await dao.write(key: 'air.quality', json: true, fetchedAt: _fetchedAt, ttl: const Duration(hours: 1));

    expect(await dao.remove(_key), isTrue);
    expect(await dao.remove(_key), isFalse);
    expect(await dao.find(_key), isNull);
    expect(await dao.find('air.quality'), isNotNull);
  });

  test('an empty key is rejected', () async {
    await expectLater(dao.write(key: '', json: true, fetchedAt: _fetchedAt, ttl: const Duration(minutes: 30)), throwsA(isA<InvalidDataException>()));
  });

  test('a stored value that is not valid JSON fails instead of reading as something else', () async {
    await database.customStatement("INSERT INTO cache_items (key, json, fetched_at, ttl_seconds) VALUES ('$_key', 'not json', '2026-12-09T03:00:00.000Z', 60)");

    await expectLater(dao.find(_key), throwsFormatException);
  });
}
