import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/shared/locale/data/datasources/locale_local_datasrc.dart';
import 'package:gh_deck/src/shared/locale/data/repositories/locale_repo_impl.dart';
import 'package:gh_deck/src/shared/locale/domain/entities/locale_preference_enum.dart';

import '../../../../../helpers/log_capture.dart';

const _key = 'app.locale';

void main() {
  late File file;
  late _Launch launch;

  setUp(() {
    final directory = Directory.systemTemp.createTempSync('locale_');
    file = File('${directory.path}/gh_deck.sqlite');
    addTearDown(() => directory.deleteSync(recursive: true));
  });

  tearDown(() => launch.quit());

  test('with nothing stored the app follows the phone', () async {
    launch = _Launch(file);

    expect((await launch.repository.watchPreference().first).toNullable(), LocalePreference.system);
  });

  test('a language picked before quitting is read back after the next launch', () async {
    launch = _Launch(file);
    expect((await launch.repository.setPreference(LocalePreference.vietnamese)).isRight(), isTrue);
    expect(await launch.database.settingsDao.read(_key, (json) => json), 'vi');
    await launch.quit();

    launch = _Launch(file);

    expect((await launch.repository.watchPreference().first).toNullable(), LocalePreference.vietnamese);
  });

  test('going back to the phone language removes the key', () async {
    launch = _Launch(file);
    await launch.repository.setPreference(LocalePreference.english);

    await launch.repository.setPreference(LocalePreference.system);

    expect(await launch.database.settingsDao.read(_key, (json) => json), isNull);
    expect((await launch.repository.watchPreference().first).toNullable(), LocalePreference.system);
  });

  test('watching emits the preference again on every change', () async {
    launch = _Launch(file);
    final repository = launch.repository;
    final emitted = expectLater(
      repository.watchPreference().map((result) => result.toNullable()),
      emitsInOrder(const [LocalePreference.system, LocalePreference.english, LocalePreference.vietnamese, LocalePreference.system]),
    );

    await pumpEventQueue();
    await repository.setPreference(LocalePreference.english);
    await pumpEventQueue();
    await repository.setPreference(LocalePreference.vietnamese);
    await pumpEventQueue();
    await repository.setPreference(LocalePreference.system);

    await emitted;
  });

  test('a stored language the app does not ship follows the phone', () async {
    launch = _Launch(file);
    await launch.database.settingsDao.write(_key, 'fr');

    expect((await launch.repository.watchPreference().first).toNullable(), LocalePreference.system);
  });

  test('a stored value that is not a string follows the phone and is logged', () async {
    final records = captureLogs();
    launch = _Launch(file);
    await launch.database.settingsDao.write(_key, 1);

    expect((await launch.repository.watchPreference().first).toNullable(), LocalePreference.system);
    expect(records.map((record) => record.message), contains('Ignored non-string value under app.locale (int)'));
  });
}

// One app launch: a database opened on the file and a repository resolving its datasource through getIt.
final class _Launch {
  _Launch(File file) : database = GDDatabase(NativeDatabase(file)) {
    getIt.registerSingleton(LocaleLocalDatasource(database.settingsDao));
  }

  final GDDatabase database;

  late final LocaleRepositoryImpl repository = LocaleRepositoryImpl();

  Future<void> quit() async {
    await getIt.reset();
    await database.close();
  }
}
