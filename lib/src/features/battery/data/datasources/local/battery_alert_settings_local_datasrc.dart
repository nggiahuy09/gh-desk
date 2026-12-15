import 'package:json_annotation/json_annotation.dart';
import 'package:logging/logging.dart';

import '../../../../../../base/gateway/database/daos/settings_dao.dart';
import 'models/battery_alert_preferences_model.dart';

final class BatteryAlertSettingsLocalDatasource {
  const BatteryAlertSettingsLocalDatasource(this._settings);

  final SettingsDao _settings;

  static Object _asIs(Object json) => json;

  // Null when nothing is stored. A value of another shape is ignored with a warning, so the defaults apply instead of failing.
  static BatteryAlertPreferencesModel? _preferencesOf(Object? json) {
    if (json == null) return null;
    if (json is! Map<String, Object?>) return _ignored(json.runtimeType);
    try {
      return BatteryAlertPreferencesModel.fromJson(json);
    } on CheckedFromJsonException {
      return _ignored(CheckedFromJsonException);
    }
  }

  static BatteryAlertPreferencesModel? _ignored(Type type) {
    _log.warning('Ignored unreadable value under $_preferencesKey ($type)');
    return null;
  }

  static const _preferencesKey = 'battery.alerts';

  static final _log = Logger('Battery');

  Stream<BatteryAlertPreferencesModel?> watchPreferences() => _settings.watch(_preferencesKey, _asIs).map(_preferencesOf);

  Future<void> writePreferences(BatteryAlertPreferencesModel preferences) => _settings.write(_preferencesKey, preferences.toJson());
}
