import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/shared/permissions/data/datasources/permission_platform_datasrc.dart';
import 'package:gh_deck/src/shared/permissions/data/repositories/permission_repo_impl.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_kind_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';

const PermissionKind _location = PermissionKind.location;
const PermissionKind _bluetooth = PermissionKind.bluetooth;

void main() {
  // watch listens for app resumes, which needs a binding.
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late _FakeDatasource location;
  late PermissionRepositoryImpl repository;

  setUp(() {
    location = _FakeDatasource(PermissionStatus.denied);
    getIt.registerSingleton(PermissionPlatformDatasources({_location: location}));
    addTearDown(getIt.reset);
    repository = PermissionRepositoryImpl();
  });

  test('checks each kind through its datasource; a kind without one is unavailable', () async {
    final result = await repository.check({_location, _bluetooth});

    expect(result.toNullable(), {_location: PermissionStatus.denied, _bluetooth: PermissionStatus.unavailable});
  });

  test('a request returns the status after the pop-up and every watcher checks again', () async {
    location.answer = PermissionStatus.granted;
    final watched = <Map<PermissionKind, PermissionStatus>?>[];
    final subscription = repository.watch({_location}).listen((result) => watched.add(result.toNullable()));
    addTearDown(subscription.cancel);
    await pumpEventQueue();

    final result = await repository.request(_location);
    await pumpEventQueue();

    expect(result.toNullable(), PermissionStatus.granted);
    expect(location.requests, 1);
    expect(watched, [
      {_location: PermissionStatus.denied},
      {_location: PermissionStatus.granted},
    ]);
  });

  test('requesting or opening settings for a kind without a datasource does nothing', () async {
    expect((await repository.request(_bluetooth)).toNullable(), PermissionStatus.unavailable);
    expect((await repository.openSettings(_bluetooth)).isRight(), isTrue);
  });

  test('opening settings goes through the datasource; a platform error is a Left', () async {
    expect((await repository.openSettings(_location)).isRight(), isTrue);
    expect(location.openedSettings, 1);

    location.error = StateError('no activity');

    expect((await repository.openSettings(_location)).isLeft(), isTrue);
    expect((await repository.check({_location})).isLeft(), isTrue);
  });

  test('a watcher checks again each time the app resumes, and keeps going after a failed check', () async {
    final watched = <Object?>[];
    final subscription = repository.watch({_location}).listen((result) => watched.add(result.fold((failure) => failure.runtimeType, (statuses) => statuses)));
    addTearDown(subscription.cancel);
    await pumpEventQueue();

    location.error = StateError('binder died');
    _resume(binding);
    await pumpEventQueue();
    location
      ..error = null
      ..status = PermissionStatus.granted;
    _resume(binding);
    await pumpEventQueue();

    expect(watched, [
      {_location: PermissionStatus.denied},
      GDUnknownException,
      {_location: PermissionStatus.granted},
    ]);
  });
}

// Leaves the app and comes back, so AppLifecycleListener reports a resume.
void _resume(TestWidgetsFlutterBinding binding) {
  const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ].forEach(binding.handleAppLifecycleStateChanged);
}

final class _FakeDatasource implements PermissionPlatformDatasource {
  _FakeDatasource(this.status);

  Error? error;
  PermissionStatus? answer;
  PermissionStatus status;
  int openedSettings = 0;
  int requests = 0;

  @override
  Future<PermissionStatus> check() async {
    final error = this.error;
    if (error != null) throw error;
    return status;
  }

  @override
  Future<PermissionStatus> request() async {
    requests++;
    status = answer ?? status;
    return check();
  }

  @override
  Future<void> openSettings() async {
    final error = this.error;
    if (error != null) throw error;
    openedSettings++;
  }
}
