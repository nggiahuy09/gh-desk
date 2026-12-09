import 'package:drift/drift.dart' show InvalidDataException;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/daos/notif_events_dao.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';

// Made-up content only: the repository is public.
const _chatKey = '0|com.example.chat|1|null|10123';
const _mailKey = '0|com.example.mail|7|null|10456';

final _postedAt = DateTime.utc(2026, 12, 9, 2, 38);

void main() {
  late GDDatabase database;
  late NotifEventsDao dao;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    dao = database.notifEventsDao;
    addTearDown(database.close);
  });

  test('a new notification reads back as written and unseen', () async {
    await _postChat(dao, body: 'Lunch at noon?');

    final rows = await dao.watchAll().first;

    expect(rows, hasLength(1));
    expect(rows.single.sourceKey, _chatKey);
    expect(rows.single.package, 'com.example.chat');
    expect(rows.single.title, 'Test Contact');
    expect(rows.single.body, 'Lunch at noon?');
    expect(rows.single.postedAt, _postedAt);
    expect(rows.single.seen, isFalse);
  });

  test('a notification may have no title or body', () async {
    await dao.upsert(sourceKey: _mailKey, package: 'com.example.mail', title: null, body: null, postedAt: _postedAt);

    final row = (await dao.watchAll().first).single;

    expect(row.title, isNull);
    expect(row.body, isNull);
  });

  test('a re-post with the same key updates the one row and makes it unseen again', () async {
    await _postChat(dao, body: 'Lunch at noon?');
    final id = (await dao.watchAll().first).single.id;
    await dao.markSeen(id);

    await _postChat(dao, body: 'Lunch at noon? Running late', postedAt: _postedAt.add(const Duration(minutes: 3)));

    final row = (await dao.watchAll().first).single;
    expect(row.id, id);
    expect(row.body, 'Lunch at noon? Running late');
    expect(row.postedAt, _postedAt.add(const Duration(minutes: 3)));
    expect(row.seen, isFalse);
  });

  test('a re-post with the same title and body only moves its time and stays seen', () async {
    await _postChat(dao, body: 'Lunch at noon?');
    final id = (await dao.watchAll().first).single.id;
    await dao.markSeen(id);

    await _postChat(dao, body: 'Lunch at noon?', postedAt: _postedAt.add(const Duration(minutes: 3)));

    final row = (await dao.watchAll().first).single;
    expect(row.postedAt, _postedAt.add(const Duration(minutes: 3)));
    expect(row.seen, isTrue);
  });

  test('a re-post that only adds or removes the title counts as changed', () async {
    await dao.upsert(sourceKey: _mailKey, package: 'com.example.mail', title: null, body: 'Digest', postedAt: _postedAt);
    final id = (await dao.watchAll().first).single.id;
    await dao.markSeen(id);

    await dao.upsert(sourceKey: _mailKey, package: 'com.example.mail', title: 'Weekly', body: 'Digest', postedAt: _postedAt);

    expect((await dao.watchAll().first).single.seen, isFalse);
  });

  test('watchAll lists the newest first and follows every change', () async {
    final emitted = <List<String>>[];
    final subscription = dao.watchAll().listen((rows) => emitted.add([for (final row in rows) row.sourceKey]));
    addTearDown(subscription.cancel);

    await pumpEventQueue();
    await _postChat(dao, body: 'First');
    await pumpEventQueue();
    await dao.upsert(sourceKey: _mailKey, package: 'com.example.mail', title: 'Digest', body: null, postedAt: _postedAt.add(const Duration(minutes: 1)));
    await pumpEventQueue();
    await dao.removePostedBefore(_postedAt.add(const Duration(seconds: 1)));
    await pumpEventQueue();

    expect(emitted, [
      <String>[],
      [_chatKey],
      [_mailKey, _chatKey],
      [_mailKey],
    ]);
  });

  test('watchAll orders by instant when notifications carry different UTC offsets', () async {
    // 10:00 at +09:00 is 01:00 UTC, an hour before the other one, though it sorts after it as text.
    await database.customStatement("INSERT INTO notif_events (source_key, package, posted_at) VALUES ('early', 'com.example.chat', '2026-12-09T10:00:00.000 +09:00')");
    await database.customStatement("INSERT INTO notif_events (source_key, package, posted_at) VALUES ('late', 'com.example.chat', '2026-12-09T02:00:00.000Z')");

    expect([for (final row in await dao.watchAll().first) row.sourceKey], ['late', 'early']);
  });

  test('the unseen count follows new notifications, markSeen and markAllSeen', () async {
    final counts = <int>[];
    final subscription = dao.watchUnseenCount().listen(counts.add);
    addTearDown(subscription.cancel);

    await pumpEventQueue();
    await _postChat(dao, body: 'First');
    await pumpEventQueue();
    await dao.upsert(sourceKey: _mailKey, package: 'com.example.mail', title: 'Digest', body: null, postedAt: _postedAt);
    await pumpEventQueue();
    final chatId = (await dao.watchAll().first).firstWhere((row) => row.sourceKey == _chatKey).id;
    await dao.markSeen(chatId);
    await pumpEventQueue();
    await dao.markAllSeen();
    await pumpEventQueue();

    expect(counts, [0, 1, 2, 1, 0]);
  });

  test('markSeen and markAllSeen report only what they changed', () async {
    await _postChat(dao, body: 'First');
    final id = (await dao.watchAll().first).single.id;

    expect(await dao.markSeen(id), isTrue);
    expect(await dao.markSeen(id), isFalse);
    expect(await dao.markSeen(id + 1), isFalse);
    expect(await dao.markAllSeen(), 0);
  });

  test('remove deletes only that notification and reports whether it existed', () async {
    await _postChat(dao, body: 'First');
    await dao.upsert(sourceKey: _mailKey, package: 'com.example.mail', title: 'Digest', body: null, postedAt: _postedAt);
    final chatId = (await dao.watchAll().first).firstWhere((row) => row.sourceKey == _chatKey).id;

    expect(await dao.remove(chatId), isTrue);
    expect(await dao.remove(chatId), isFalse);
    expect([for (final row in await dao.watchAll().first) row.sourceKey], [_mailKey]);
  });

  test('removePostedBefore keeps notifications posted at or after the cutoff', () async {
    final cutoff = _postedAt.subtract(const Duration(days: 7));
    await dao.upsert(sourceKey: 'old', package: 'com.example.chat', title: null, body: null, postedAt: cutoff.subtract(const Duration(milliseconds: 1)));
    await dao.upsert(sourceKey: 'edge', package: 'com.example.chat', title: null, body: null, postedAt: cutoff);
    await dao.upsert(sourceKey: 'new', package: 'com.example.chat', title: null, body: null, postedAt: _postedAt);

    expect(await dao.removePostedBefore(cutoff), 1);
    expect([for (final row in await dao.watchAll().first) row.sourceKey], ['new', 'edge']);
  });

  test('an empty key or package is rejected', () async {
    await expectLater(dao.upsert(sourceKey: '', package: 'com.example.chat', title: null, body: null, postedAt: _postedAt), throwsA(isA<InvalidDataException>()));
    await expectLater(dao.upsert(sourceKey: _chatKey, package: '', title: null, body: null, postedAt: _postedAt), throwsA(isA<InvalidDataException>()));
    expect(await dao.watchAll().first, isEmpty);
  });
}

Future<void> _postChat(NotifEventsDao dao, {required String body, DateTime? postedAt}) =>
    dao.upsert(sourceKey: _chatKey, package: 'com.example.chat', title: 'Test Contact', body: body, postedAt: postedAt ?? _postedAt);
