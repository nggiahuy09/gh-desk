import 'package:flutter/services.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/gateway/platform/gd_poller.dart';
import '../../../../../base/gateway/platform/pigeon/network_api.g.dart';

final class NetworkPlatformDatasource {
  const NetworkPlatformDatasource(this._api);

  final NetworkApi _api;

  // Thrown by NetworkApiImpl.kt.
  static const _usageAccessDeniedCode = 'usageAccessDenied';

  // Read while the app shows; see GDPoller.
  Stream<PlatformTrafficCounters> watchCounters(Duration interval) => GDPoller(_api.readCounters, (_) => interval).stream;

  Future<PlatformDataUsage> readMobileUsage({required DateTime from, required DateTime to}) async {
    try {
      return await _api.readMobileUsage(from.millisecondsSinceEpoch, to.millisecondsSinceEpoch);
    } on PlatformException catch (error, stackTrace) {
      if (error.code != _usageAccessDeniedCode) rethrow;
      throw GDUsageAccessException(error, stackTrace);
    }
  }
}
