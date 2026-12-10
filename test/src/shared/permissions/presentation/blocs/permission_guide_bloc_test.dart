import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_kind_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';
import 'package:gh_deck/src/shared/permissions/presentation/blocs/permission_guide_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../helpers/fake_permission_repo.dart';
import '../../../../../helpers/log_capture.dart';

const PermissionKind _location = PermissionKind.location;

final _failure = GDUnknownException(StateError('platform'), StackTrace.empty);

void main() {
  test('starts loading, then shows the current status', () async {
    final bloc = _createBloc(FakePermissionRepository({_location: PermissionStatus.denied}));

    expect(bloc.state, const PermissionGuideLoadingState());
    expect(await bloc.stream.first, const PermissionGuideLoadedState(status: PermissionStatus.denied));
  });

  test('Allow shows the pop-up; a grant ends the guide and is logged', () async {
    final records = captureLogs();
    final repository = FakePermissionRepository({_location: PermissionStatus.denied})..answerRequest(_location, PermissionStatus.granted);
    final bloc = _createBloc(repository);
    await bloc.stream.first;

    bloc.add(const PermissionGuideRequestEvent());

    expect(await bloc.stream.firstWhere((state) => state is PermissionGuideGrantedState), const PermissionGuideGrantedState());
    expect(repository.requests, [_location]);
    expect(records.map((record) => record.message), contains('location granted'));
  });

  test('a pop-up answered "Don\'t allow" leaves the guide on the new status', () async {
    final repository = FakePermissionRepository({_location: PermissionStatus.denied})..answerRequest(_location, PermissionStatus.blocked);
    final bloc = _createBloc(repository);
    await bloc.stream.first;

    bloc.add(const PermissionGuideRequestEvent());
    await pumpEventQueue();

    expect(bloc.state, const PermissionGuideLoadedState(status: PermissionStatus.blocked));
  });

  test('a grant made in system Settings ends the guide once the app is back', () async {
    final repository = FakePermissionRepository({_location: PermissionStatus.blocked});
    final bloc = _createBloc(repository);
    await bloc.stream.first;

    bloc.add(const PermissionGuideOpenSettingsEvent());
    await pumpEventQueue();
    repository.setStatus(_location, PermissionStatus.granted);
    await pumpEventQueue();

    expect(repository.openedSettings, [_location]);
    expect(bloc.state, const PermissionGuideGrantedState());
  });

  test('a failure to open system Settings is reported each time and logged', () async {
    final records = captureLogs();
    final bloc = _createBloc(FakePermissionRepository({_location: PermissionStatus.blocked}, actionFailure: _failure));
    await pumpEventQueue();
    final states = expectLater(
      bloc.stream,
      emitsInOrder(const [
        PermissionGuideActionErrorState(status: PermissionStatus.blocked),
        PermissionGuideLoadedState(status: PermissionStatus.blocked),
        PermissionGuideActionErrorState(status: PermissionStatus.blocked),
      ]),
    );

    bloc.add(const PermissionGuideOpenSettingsEvent());
    await pumpEventQueue();
    bloc.add(const PermissionGuideOpenSettingsEvent());

    await states;
    expect(records.map((record) => record.message), contains('Opening settings for location failed'));
  });

  test('Check again reads the status now', () async {
    final repository = FakePermissionRepository({_location: PermissionStatus.unavailable});
    final bloc = _createBloc(repository);
    await bloc.stream.first;

    bloc.add(const PermissionGuideCheckAgainEvent());
    await pumpEventQueue();

    expect(bloc.state, const PermissionGuideLoadedState(status: PermissionStatus.unavailable));
  });

  test('a failed check shows the error and is logged', () async {
    final records = captureLogs();
    final bloc = _createBloc(FakePermissionRepository(const {}, failure: _failure));

    expect(await bloc.stream.first, const PermissionGuideLoadErrorState());
    expect(records.singleWhere((record) => record.level == Level.SEVERE).message, 'Checking location failed');
  });
}

PermissionGuideBloc _createBloc(FakePermissionRepository repository) {
  registerPermissionRepository(repository);
  final bloc = PermissionGuideBloc(permission: _location);
  addTearDown(bloc.close);
  return bloc;
}
