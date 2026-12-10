import 'dart:convert';

import 'package:logging/logging.dart';

import '../../../../../base/gateway/database/daos/settings_dao.dart';

final class FeatureRegistryLocalDatasource {
  const FeatureRegistryLocalDatasource(this._settings);

  final SettingsDao _settings;

  static String _keyOf(String id) => 'feature.$id.enabled';

  // A stored value that is not valid JSON or not a bool is left out, so that module falls back to its default instead of failing every status.
  static Map<String, bool> _flagsOf(Map<String, String> idsByKey, Map<String, String> jsonByKey) {
    final flags = <String, bool>{};
    for (final MapEntry(:key, value: json) in jsonByKey.entries) {
      final Object? value;
      try {
        value = jsonDecode(json);
      } on FormatException {
        _log.warning('Ignored invalid JSON under $key');
        continue;
      }
      if (value is bool) {
        flags[idsByKey[key]!] = value;
      } else {
        _log.warning('Ignored non-bool value under $key (${value.runtimeType})');
      }
    }
    return flags;
  }

  static final _log = Logger('FeatureRegistry');

  Stream<Map<String, bool>> watchEnabledFlags(List<String> ids) {
    final idsByKey = {for (final id in ids) _keyOf(id): id};
    return _settings.watchManyJson(idsByKey.keys).map((jsonByKey) => _flagsOf(idsByKey, jsonByKey));
  }

  Future<void> writeEnabled(String id, {required bool isEnabled}) => _settings.write(_keyOf(id), isEnabled);
}
