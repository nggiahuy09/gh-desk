import 'package:drift/drift.dart' show InvalidDataException;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/daos/settings_dao.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';

const _key = 'feature.weather.enabled';

void main() {
  late GDDatabase database;
  late SettingsDao dao;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    dao = database.settingsDao;
    addTearDown(database.close);
  });

  test('a key never written reads as null', () async {
    expect(await dao.read(_key), isNull);
  });

  test('every JSON value type reads back as written', () async {
    const values = <String, Object>{
      'bool': true,
      'int': 42,
      'double': 21.5,
      'string': 'vi',
      'list': ['home', 'weather'],
      'map': {'city': 'Hà Nội', 'lat': 21.03},
    };
    for (final entry in values.entries) {
      await dao.write(entry.key, entry.value);
    }

    for (final entry in values.entries) {
      expect(await dao.read(entry.key), entry.value, reason: entry.key);
    }
  });

  test('writing an existing key replaces its value without adding a row', () async {
    await dao.write(_key, true);
    await dao.write(_key, false);

    expect(await dao.read(_key), false);
    expect(await database.select(database.settingsTable).get(), hasLength(1));
  });

  test('remove deletes only that key and reports whether it existed', () async {
    await dao.write(_key, true);
    await dao.write('app.locale', 'vi');

    expect(await dao.remove(_key), isTrue);
    expect(await dao.remove(_key), isFalse);
    expect(await dao.read(_key), isNull);
    expect(await dao.read('app.locale'), 'vi');
  });

  test('watch emits the current value, every change, then null once removed', () async {
    final emitted = expectLater(dao.watch(_key), emitsInOrder(<Object?>[null, true, false, null]));

    await pumpEventQueue();
    await dao.write(_key, true);
    await pumpEventQueue();
    await dao.write(_key, false);
    await pumpEventQueue();
    await dao.remove(_key);

    await emitted;
  });

  test('an empty key is rejected', () async {
    await expectLater(dao.write('', true), throwsA(isA<InvalidDataException>()));
  });

  test('a stored value that is not valid JSON fails instead of reading as something else', () async {
    await database.customStatement("INSERT INTO settings (key, value) VALUES ('$_key', 'not json')");

    await expectLater(dao.read(_key), throwsFormatException);
  });
}
