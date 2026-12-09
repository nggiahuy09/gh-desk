import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/settings/presentation/blocs/settings_modules_bloc.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_module_entity.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_status_entity.dart';
import 'package:logging/logging.dart';

import '../../../../../helpers/fake_feature_registry.dart';
import '../../../../../helpers/log_capture.dart';

const _clock = FeatureModuleEntity(dependsOn: [], id: 'clock', enabledByDefault: true, title: _title);
const _pcLink = FeatureModuleEntity(dependsOn: [], id: 'pcLink', enabledByDefault: false, title: _title);
const _macroPad = FeatureModuleEntity(dependsOn: ['pcLink'], id: 'macroPad', enabledByDefault: true, title: _title);

const List<FeatureModuleEntity> _modules = [_clock, _pcLink, _macroPad];

final _failure = GDUnknownException(StateError('disk'), StackTrace.empty);

void main() {
  late FakeFeatureRegistryRepository repository;

  setUp(() {
    repository = FakeFeatureRegistryRepository();
    registerFeatureRegistry(_modules, repository);
  });

  test('starts loading, then shows every module resolved from the stored switches', () async {
    final bloc = SettingsModulesBloc();
    addTearDown(bloc.close);

    expect(bloc.state, const SettingsModulesLoadingState());
    expect(
      await bloc.stream.first,
      const SettingsModulesLoadedState(
        statuses: [
          FeatureStatusEntity(module: _clock, isEnabled: true),
          FeatureStatusEntity(module: _pcLink, isEnabled: false),
          FeatureStatusEntity(module: _macroPad, isEnabled: true, blockedBy: _pcLink),
        ],
      ),
    );
  });

  test('a failed read shows the error and is logged; the next good read brings the list back', () async {
    final records = captureLogs();
    final bloc = SettingsModulesBloc();
    addTearDown(bloc.close);
    final states = expectLater(bloc.stream, emitsInOrder([isA<SettingsModulesLoadedState>(), const SettingsModulesLoadErrorState(), isA<SettingsModulesLoadedState>()]));

    await pumpEventQueue();
    repository.emitFailure(_failure);
    await pumpEventQueue();
    repository.emitStored();

    await states;
    final record = records.singleWhere((record) => record.level == Level.SEVERE);
    expect(record.message, 'Module statuses failed to load');
    expect(record.error, _failure.error);
  });

  test('a toggle stores the switch, the list follows the stored value, and it is logged', () async {
    final records = captureLogs();
    final bloc = SettingsModulesBloc();
    addTearDown(bloc.close);
    await bloc.stream.first;

    bloc.add(const SettingsModuleToggleEvent(_pcLink, isEnabled: true));
    final next = await bloc.stream.first;

    expect(repository.writes, [('pcLink', true)]);
    expect(next.statuses.map((status) => status.isActive), [true, true, true]);
    expect(records.map((record) => record.message), contains('Module pcLink switched on'));
  });

  test('a failed toggle keeps the list and reports an error each time it fails', () async {
    await getIt.reset();
    repository = FakeFeatureRegistryRepository(_failure);
    registerFeatureRegistry(_modules, repository);
    final bloc = SettingsModulesBloc();
    addTearDown(bloc.close);
    final loaded = await bloc.stream.first;
    final states = expectLater(
      bloc.stream,
      emitsInOrder([
        SettingsModuleToggleErrorState(statuses: loaded.statuses),
        SettingsModulesLoadedState(statuses: loaded.statuses),
        SettingsModuleToggleErrorState(statuses: loaded.statuses),
      ]),
    );

    bloc.add(const SettingsModuleToggleEvent(_clock, isEnabled: false));
    await pumpEventQueue();
    bloc.add(const SettingsModuleToggleEvent(_clock, isEnabled: false));

    await states;
    expect(repository.writes, [('clock', false), ('clock', false)]);
  });
  test('a failed toggle while a read error is showing keeps the error instead of an empty list', () async {
    await getIt.reset();
    repository = FakeFeatureRegistryRepository(_failure);
    registerFeatureRegistry(_modules, repository);
    final bloc = SettingsModulesBloc();
    addTearDown(bloc.close);
    await bloc.stream.first;
    await pumpEventQueue();
    repository.emitFailure(_failure);
    await pumpEventQueue();
    expect(bloc.state, const SettingsModulesLoadErrorState());

    bloc.add(const SettingsModuleToggleEvent(_clock, isEnabled: false));
    await pumpEventQueue();

    expect(repository.writes, [('clock', false)]);
    expect(bloc.state, const SettingsModulesLoadErrorState());
  });
}

String _title(GDLocalizations strings) => 'Module';
