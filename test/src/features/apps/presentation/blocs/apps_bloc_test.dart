import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/src/features/apps/presentation/blocs/apps_bloc.dart';

import '../../../../../helpers/fake_apps_repo.dart';
import '../../../../../helpers/log_capture.dart';

final _failure = GDUnknownException(PlatformException(code: 'gone', message: 'com.example.clock'), StackTrace.empty);

void main() {
  test('reads the apps at once, starting from loading', () async {
    final (:bloc, :apps) = _start();
    expect(bloc.state, AppsLoadingState());

    await pumpEventQueue();
    expect(bloc.state, AppsLoadedState(apps: apps.apps));
  });

  test('a failed first read can be tried again', () async {
    final logs = captureLogs();
    final (:bloc, :apps) = _start(listFailure: _failure);
    await pumpEventQueue();
    expect(bloc.state, AppsLoadErrorState());
    expect(logs.map((record) => record.message), ['Reading the apps failed']);

    apps.listFailure = null;
    bloc.add(const AppsRefreshEvent());
    await pumpEventQueue();
    expect(bloc.state, AppsLoadedState(apps: apps.apps));
  });

  test('a later read shows an app that came, and a failed one keeps the list', () async {
    final (:bloc, :apps) = _start();
    await pumpEventQueue();

    apps.apps = [installedApp('Clock')];
    bloc.add(const AppsRefreshEvent());
    await pumpEventQueue();
    expect(bloc.state, AppsLoadedState(apps: [installedApp('Clock')]));

    apps.listFailure = _failure;
    bloc.add(const AppsRefreshEvent());
    await pumpEventQueue();
    expect(bloc.state, AppsLoadedState(apps: [installedApp('Clock')]));
  });

  test('an icon is read once, and again only after it failed', () async {
    final (:bloc, :apps) = _start();
    await pumpEventQueue();
    final clock = installedApp('Clock');

    apps.iconFailure = _failure;
    bloc.add(AppsIconLoadEvent(clock, 96));
    await pumpEventQueue();
    expect(bloc.state.icons, isEmpty);

    apps.iconFailure = null;
    bloc
      ..add(AppsIconLoadEvent(clock, 96))
      ..add(AppsIconLoadEvent(clock, 96));
    await pumpEventQueue();
    expect(bloc.state.icons, {clock: appIcon});
    expect(apps.iconRequests, ['Clock', 'Clock']);

    bloc.add(const AppsRefreshEvent());
    await pumpEventQueue();
    expect(bloc.state.icons, {clock: appIcon});
  });

  test('an app that does not open is reported each time, the list is read again, and the log does not name it', () async {
    final logs = captureLogs();
    final (:bloc, :apps) = _start();
    await pumpEventQueue();
    final states = <AppsState>[];
    final subscription = bloc.stream.listen(states.add);
    addTearDown(subscription.cancel);

    apps
      ..openFailure = _failure
      ..apps = [installedApp('Mail')];
    bloc.add(AppsOpenEvent(installedApp('Clock')));
    await pumpEventQueue();
    bloc.add(AppsOpenEvent(installedApp('Clock')));
    await pumpEventQueue();

    expect(states.whereType<AppsOpenErrorState>().map((state) => state.appLabel), ['Clock', 'Clock']);
    expect(bloc.state, AppsLoadedState(apps: [installedApp('Mail')]));
    expect(logs, hasLength(2));
    expect(logs.map((record) => '${record.message} ${record.error}').join().toLowerCase(), isNot(contains('clock')));
  });

  test('an app that opens changes nothing', () async {
    final (:bloc, :apps) = _start();
    await pumpEventQueue();
    final before = bloc.state;

    bloc.add(AppsOpenEvent(installedApp('Mail')));
    await pumpEventQueue();
    expect(apps.opened, ['Mail']);
    expect(bloc.state, same(before));
  });
}

({FakeAppsRepository apps, AppsBloc bloc}) _start({GDException? listFailure}) {
  final apps = FakeAppsRepository(['Clock', 'Mail'])..listFailure = listFailure;
  registerAppsRepository(apps);
  final bloc = AppsBloc();
  addTearDown(bloc.close);
  return (apps: apps, bloc: bloc);
}
