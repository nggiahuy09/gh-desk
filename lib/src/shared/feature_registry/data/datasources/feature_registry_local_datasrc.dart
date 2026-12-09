import '../../../../../base/gateway/database/daos/settings_dao.dart';

final class FeatureRegistryLocalDatasource {
  const FeatureRegistryLocalDatasource(this._settings);

  final SettingsDao _settings;

  static String _keyOf(String id) => 'feature.$id.enabled';

  // A stored value that is not a bool fails the read instead of passing as a default.
  static bool _asFlag(Object json) => json as bool;

  Stream<Map<String, bool>> watchEnabledFlags(List<String> ids) {
    final idsByKey = {for (final id in ids) _keyOf(id): id};
    return _settings.watchMany(idsByKey.keys, _asFlag).map((flags) => {for (final MapEntry(:key, :value) in flags.entries) idsByKey[key]!: value});
  }

  Future<void> writeEnabled(String id, {required bool isEnabled}) => _settings.write(_keyOf(id), isEnabled);
}
