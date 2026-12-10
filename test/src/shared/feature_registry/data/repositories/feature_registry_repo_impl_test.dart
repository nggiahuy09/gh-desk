import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/shared/feature_registry/data/datasources/feature_registry_local_datasrc.dart';
import 'package:gh_deck/src/shared/feature_registry/data/repositories/feature_registry_repo_impl.dart';

import '../../../../../helpers/log_capture.dart';

const _ids = ['clock', 'pcLink'];

void main() {
  late File file;
  late _Launch launch;

  setUp(() {
    final directory = Directory.systemTemp.createTempSync('feature_registry_');
    file = File('${directory.path}/gh_deck.sqlite');
    addTearDown(() => directory.deleteSync(recursive: true));
  });

  tearDown(() => launch.quit());

  test('a switch set before quitting is read back after the next launch', () async {
    launch = _Launch(file);
    expect((await launch.repository.setEnabled('pcLink', isEnabled: false)).isRight(), isTrue);
    await launch.quit();

    launch = _Launch(file);

    expect((await launch.repository.watchEnabledFlags(_ids).first).toNullable(), {'pcLink': false});
  });

  test('watching emits only switched ids, then again on every change', () async {
    launch = _Launch(file);
    final repository = launch.repository;
    final emitted = expectLater(
      repository.watchEnabledFlags(_ids).map((result) => result.toNullable()),
      emitsInOrder(const <Map<String, bool>>[
        {},
        {'clock': true},
        {'clock': false},
      ]),
    );

    await pumpEventQueue();
    await repository.setEnabled('clock', isEnabled: true);
    await pumpEventQueue();
    await repository.setEnabled('clock', isEnabled: false);

    await emitted;
  });

  test('flags of ids not asked for, and other settings, are left out', () async {
    launch = _Launch(file);
    await launch.repository.setEnabled('weather', isEnabled: true);
    await launch.database.settingsDao.write('app.locale', 'vi');

    expect((await launch.repository.watchEnabledFlags(_ids).first).toNullable(), isEmpty);
    expect((await launch.repository.watchEnabledFlags(const []).first).toNullable(), isEmpty);
  });

  test('a stored flag that is not a bool is left out and logged, so only that module falls back to its default', () async {
    final records = captureLogs();
    launch = _Launch(file);
    await launch.database.settingsDao.write('feature.clock.enabled', 'yes');
    await launch.repository.setEnabled('pcLink', isEnabled: false);

    final result = await launch.repository.watchEnabledFlags(_ids).first;

    expect(result.toNullable(), {'pcLink': false});
    expect(records.map((record) => record.message), contains('Ignored non-bool value under feature.clock.enabled (String)'));
  });

  test('a stored flag that is not valid JSON is left out and logged, so only that module falls back to its default', () async {
    final records = captureLogs();
    launch = _Launch(file);
    await launch.database.customStatement("INSERT INTO settings (key, value) VALUES ('feature.clock.enabled', 'not json')");
    await launch.repository.setEnabled('pcLink', isEnabled: false);

    final result = await launch.repository.watchEnabledFlags(_ids).first;

    expect(result.toNullable(), {'pcLink': false});
    expect(records.map((record) => record.message), contains('Ignored invalid JSON under feature.clock.enabled'));
  });
}

// One app launch: a database opened on the file and a repository resolving its datasource through getIt.
final class _Launch {
  _Launch(File file) : database = GDDatabase(NativeDatabase(file)) {
    getIt.registerSingleton(FeatureRegistryLocalDatasource(database.settingsDao));
  }

  final GDDatabase database;

  late final FeatureRegistryRepositoryImpl repository = FeatureRegistryRepositoryImpl();

  Future<void> quit() async {
    await getIt.reset();
    await database.close();
  }
}
