import '../../../../../../base/gateway/platform/gd_poller.dart';
import '../../../../../../base/gateway/platform/pigeon/battery_api.g.dart';

final class BatteryPlatformDatasource {
  const BatteryPlatformDatasource(this._api);

  final BatteryApi _api;

  // nextReadIn is given null after a failed read; see GDPoller.
  Stream<PlatformBatterySnapshot> watch(Duration Function(PlatformBatterySnapshot? snapshot) nextReadIn) => GDPoller(_api.read, nextReadIn).stream;
}
