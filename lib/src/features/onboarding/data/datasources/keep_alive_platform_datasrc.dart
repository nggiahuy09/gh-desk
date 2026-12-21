import 'dart:io';

import '../../../../../base/gateway/platform/pigeon/keep_alive_api.g.dart';

export '../../../../../base/gateway/platform/pigeon/keep_alive_api.g.dart' show KeepAliveStatus, KeepAliveStep;

final class KeepAlivePlatformDatasource {
  final _api = KeepAliveApi();

  static bool get isSupported => Platform.isAndroid;

  Future<KeepAliveStatus> read() => _api.read();

  Future<bool> openAutoStartSettings() => _api.openAutoStartSettings();

  Future<void> openBatterySettings() => _api.openBatterySettings();

  Future<void> confirm(KeepAliveStep step, {required bool confirmed}) =>
      _api.setConfirmation(step, confirmed ? KeepAliveConfirmation.confirmed : KeepAliveConfirmation.unconfirmed);

  Future<void> dismissIntro() => _api.dismissIntro();
}
