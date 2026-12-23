import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/daos/water_logs_dao.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';

final _from = DateTime.utc(2026, 12, 9);
final _to = DateTime.utc(2026, 12, 10);

void main() {
  late GDDatabase database;
  late WaterLogsDao dao;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    dao = database.waterLogsDao;
    addTearDown(database.close);
  });

  test('the total is 0 ml before anything is logged', () async {
    expect(await dao.watchTotalMl(from: _from, to: _to).first, 0);
  });

  test('the total counts logs from the start up to, not including, the end', () async {
    await dao.add(250, _from);
    await dao.add(150, _to.subtract(const Duration(milliseconds: 1)));
    await dao.add(500, _to);
    await dao.add(500, _from.subtract(const Duration(milliseconds: 1)));

    expect(await dao.watchTotalMl(from: _from, to: _to).first, 400);
  });

  test('the total follows every glass added and removed', () async {
    final totals = <int>[];
    final subscription = dao.watchTotalMl(from: _from, to: _to).listen(totals.add);
    addTearDown(subscription.cancel);

    await pumpEventQueue();
    final first = await dao.add(250, _from.add(const Duration(hours: 9)));
    await pumpEventQueue();
    await dao.add(150, _from.add(const Duration(hours: 10)));
    await pumpEventQueue();
    await dao.remove(first);
    await pumpEventQueue();

    expect(totals, [0, 250, 400, 150]);
  });

  test('the total compares instants, not the stored text, when logs carry different UTC offsets', () async {
    // 08:30 at +09:00 is 23:30 UTC the day before; as text it sorts inside the UTC day.
    await database.customStatement("INSERT INTO water_logs (ml, at) VALUES (250, '2026-12-09T08:30:00.000 +09:00')");
    await database.customStatement("INSERT INTO water_logs (ml, at) VALUES (150, '2026-12-08T22:00:00.000 -05:00')");

    expect(await dao.watchTotalMl(from: _from, to: _to).first, 150);
  });

  test('removing a missing log reports false', () async {
    expect(await dao.remove(42), isFalse);
  });

  test('a glass of 0 ml or less is rejected', () async {
    for (final ml in [0, -250]) {
      await expectLater(dao.add(ml, _from), throwsA(predicate<Object>((error) => error.toString().contains('CHECK constraint failed'))), reason: '$ml ml');
    }
    expect(await database.select(database.waterLogsTable).get(), isEmpty);
  });

  test('the latest glass is the most recent in time, whatever order it was logged in', () async {
    expect(await dao.watchLatest(from: _from, to: _to).first, isNull);

    await dao.add(250, _from.add(const Duration(hours: 10)));
    final latest = await dao.add(150, _from.add(const Duration(hours: 11)));
    await dao.add(500, _from.add(const Duration(hours: 9)));

    final row = await dao.watchLatest(from: _from, to: _to).first;
    expect(row?.id, latest);
    expect(row?.ml, 150);
    expect(row?.at, _from.add(const Duration(hours: 11)));
  });

  test('the latest glass is the most recent instant when logs carry different UTC offsets', () async {
    // 10:00 at +09:00 is 01:00 UTC, an hour before the other glass, though it sorts after it as text.
    await database.customStatement("INSERT INTO water_logs (ml, at) VALUES (250, '2026-12-09T10:00:00.000 +09:00')");
    await database.customStatement("INSERT INTO water_logs (ml, at) VALUES (150, '2026-12-09T02:00:00.000Z')");

    expect((await dao.watchLatest(from: _from, to: _to).first)?.ml, 150);
  });
}
