import '../../../../../base/gateway/platform/gd_poller.dart';
import '../../../../../base/gateway/platform/pigeon/network_api.g.dart';

final class NetworkPlatformDatasource {
  const NetworkPlatformDatasource(this._api);

  final NetworkApi _api;

  // Read while the app shows; see GDPoller.
  Stream<PlatformTrafficCounters> watchCounters(Duration interval) => GDPoller(_api.readCounters, (_) => interval).stream;

  Future<PlatformDataUsage> readMobileUsage({required DateTime from, required DateTime to}) => _api.readMobileUsage(from.millisecondsSinceEpoch, to.millisecondsSinceEpoch);
}
