import 'dart:typed_data';

import '../../../../../base/gateway/platform/pigeon/apps_api.g.dart';

final class AppsPlatformDatasource {
  const AppsPlatformDatasource(this._api);

  final AppsApi _api;

  Future<List<PlatformApp>> readApps() => _api.readApps();

  Future<Uint8List> readIcon({required String activityName, required String packageName, required int sizePx}) => _api.readIcon(packageName, activityName, sizePx);

  Future<void> openApp({required String activityName, required String packageName}) => _api.openApp(packageName, activityName);
}
