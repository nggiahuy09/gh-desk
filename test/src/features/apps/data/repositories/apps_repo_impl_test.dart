import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/apps_api.g.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/apps/data/datasources/apps_platform_datasrc.dart';
import 'package:gh_deck/src/features/apps/data/repositories/apps_repo_impl.dart';
import 'package:gh_deck/src/features/apps/domain/entities/installed_app_entity.dart';

const _clock = InstalledAppEntity(activityName: 'com.example.clock.Main', label: 'Clock', packageName: 'com.example.clock');
const _timer = InstalledAppEntity(activityName: 'com.example.clock.Timer', label: 'Timer', packageName: 'com.example.clock');

void main() {
  tearDown(getIt.reset);

  test('keeps the order of the phone and both icons of one app', () async {
    final repository = _repositoryWith(_FakeAppsApi([_platformAppOf(_timer), _platformAppOf(_clock)]));

    expect((await repository.getApps()).toNullable(), [_timer, _clock]);
  });

  test('an app without a name shows its package name', () async {
    final repository = _repositoryWith(
      _FakeAppsApi([
        PlatformApp(activityName: 'a.Main', label: ' \n', packageName: 'com.example.a'),
        PlatformApp(activityName: 'b.Main', label: ' Notes ', packageName: 'com.example.b'),
      ]),
    );

    expect((await repository.getApps()).toNullable()?.map((app) => app.label), ['com.example.a', 'Notes']);
  });

  test('a phone with no other app gives an empty list, not a failure', () async {
    expect((await _repositoryWith(_FakeAppsApi(const [])).getApps()).toNullable(), isEmpty);
  });

  test('asks for the icon and opens the screen of the very icon tapped', () async {
    final api = _FakeAppsApi([_platformAppOf(_clock), _platformAppOf(_timer)]);
    final repository = _repositoryWith(api);

    expect((await repository.getIcon(_timer, 96)).toNullable(), _FakeAppsApi.icon);
    expect((await repository.open(_timer)).isRight(), isTrue);
    expect(api.calls, ['icon com.example.clock/com.example.clock.Timer 96', 'open com.example.clock/com.example.clock.Timer']);
  });

  test('an app removed meanwhile, or a platform without the API, is a failure and never throws', () async {
    final repository = _repositoryWith(_FakeAppsApi(const [])..failure = PlatformException(code: 'ActivityNotFoundException'));

    expect((await repository.getApps()).getLeft().toNullable(), isA<GDUnknownException>());
    expect((await repository.getIcon(_clock, 96)).getLeft().toNullable(), isA<GDUnknownException>());
    expect((await repository.open(_clock)).getLeft().toNullable(), isA<GDUnknownException>());
  });
}

AppsRepositoryImpl _repositoryWith(_FakeAppsApi api) {
  getIt.registerSingleton(AppsPlatformDatasource(api));
  return AppsRepositoryImpl();
}

PlatformApp _platformAppOf(InstalledAppEntity app) => PlatformApp(activityName: app.activityName, label: app.label, packageName: app.packageName);

// The given apps, or failure thrown while there is one; no platform channel.
final class _FakeAppsApi extends AppsApi {
  _FakeAppsApi(this._apps);

  final List<PlatformApp> _apps;

  static final icon = Uint8List.fromList([1, 2, 3]);

  final List<String> calls = [];
  PlatformException? failure;

  @override
  Future<void> openApp(String packageName, String activityName) async {
    if (failure case final failure?) throw failure;
    calls.add('open $packageName/$activityName');
  }

  @override
  Future<List<PlatformApp>> readApps() async {
    if (failure case final failure?) throw failure;
    return _apps;
  }

  @override
  Future<Uint8List> readIcon(String packageName, String activityName, int sizePx) async {
    if (failure case final failure?) throw failure;
    calls.add('icon $packageName/$activityName $sizePx');
    return icon;
  }
}
