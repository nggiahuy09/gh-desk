import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/shell/presentation/blocs/shell_bloc.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_module_entity.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_kind_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';
import 'package:logging/logging.dart';

import '../../../../../helpers/fake_feature_registry.dart';
import '../../../../../helpers/fake_permission_repo.dart';
import '../../../../../helpers/log_capture.dart';

const _clock = FeatureModuleEntity(dependsOn: [], id: 'clock', enabledByDefault: true, title: _title);
const _battery = FeatureModuleEntity(dependsOn: [], id: 'battery', enabledByDefault: true, title: _title);
const _pcLink = FeatureModuleEntity(dependsOn: [], id: 'pcLink', enabledByDefault: false, title: _title);
const _macroPad = FeatureModuleEntity(dependsOn: ['pcLink'], id: 'macroPad', enabledByDefault: true, title: _title);
const _weather = FeatureModuleEntity(dependsOn: [], id: 'weather', enabledByDefault: true, title: _title, permissions: [PermissionKind.location]);

const List<FeatureModuleEntity> _modules = [_clock, _battery, _pcLink, _macroPad, _weather];

// Every module but battery has a page.
final Map<String, Widget Function(BuildContext context)> _pages = {
  for (final id in const ['clock', 'pcLink', 'macroPad', 'weather']) id: (_) => const SizedBox(),
};

final _failure = GDUnknownException(StateError('disk'), StackTrace.empty);

void main() {
  late FakeFeatureRegistryRepository repository;
  late FakePermissionRepository permissions;

  setUp(() {
    repository = FakeFeatureRegistryRepository();
    permissions = FakePermissionRepository(const {PermissionKind.location: PermissionStatus.denied});
    registerFeatureRegistry(_modules, repository, permissions, _pages);
  });

  test('starts with Home alone, then lists the active modules that have a page, in registry order', () async {
    final bloc = _bloc();

    expect(bloc.state, const ShellInitState());
    expect(await bloc.stream.first, const ShellPagesChangedState(moduleIds: ['clock']));
  });

  test('switching a module on adds its page and the pages of modules waiting on it; switching it off takes them away', () async {
    final bloc = _bloc();
    await bloc.stream.first;
    final states = expectLater(
      bloc.stream,
      emitsInOrder([
        const ShellPagesChangedState(moduleIds: ['clock', 'pcLink', 'macroPad']),
        const ShellPagesChangedState(moduleIds: ['clock']),
      ]),
    );

    await repository.setEnabled('pcLink', isEnabled: true);
    await pumpEventQueue();
    await repository.setEnabled('pcLink', isEnabled: false);

    await states;
  });

  test('switching a module without a page changes nothing', () async {
    final bloc = _bloc();
    await bloc.stream.first;
    final states = <ShellState>[];
    bloc.stream.listen(states.add);

    await repository.setEnabled('battery', isEnabled: false);
    await pumpEventQueue();

    expect(states, isEmpty);
  });

  test('a module missing its permission gets its page once the permission is granted, and loses it when revoked', () async {
    final bloc = _bloc();
    await bloc.stream.first;
    final states = expectLater(
      bloc.stream,
      emitsInOrder([
        const ShellPagesChangedState(moduleIds: ['clock', 'weather']),
        const ShellPagesChangedState(moduleIds: ['clock']),
      ]),
    );

    permissions.setStatus(PermissionKind.location, PermissionStatus.granted);
    await pumpEventQueue();
    permissions.setStatus(PermissionKind.location, PermissionStatus.blocked);

    await states;
  });

  test('a failed read keeps the pages showing and is logged; the next good read applies', () async {
    final records = captureLogs();
    final bloc = _bloc();
    await repository.setEnabled('pcLink', isEnabled: true);
    await pumpEventQueue();
    expect(bloc.state, const ShellPagesChangedState(moduleIds: ['clock', 'pcLink', 'macroPad']));

    repository.emitFailure(_failure);
    await pumpEventQueue();

    expect(bloc.state, const ShellPagesChangedState(moduleIds: ['clock', 'pcLink', 'macroPad']));
    final record = records.singleWhere((record) => record.level == Level.SEVERE);
    expect(record.message, 'Module statuses failed to load; keeping the current pages');
    expect(record.error, _failure.error);

    await repository.setEnabled('clock', isEnabled: false);
    await pumpEventQueue();

    expect(bloc.state, const ShellPagesChangedState(moduleIds: ['pcLink', 'macroPad']));
  });
}

ShellBloc _bloc() {
  final bloc = ShellBloc(pageModuleIds: _pages.keys.toSet());
  addTearDown(bloc.close);
  return bloc;
}

String _title(GDLocalizations strings) => strings.appTitle;
