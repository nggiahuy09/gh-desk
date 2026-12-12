import 'package:json_annotation/json_annotation.dart';
import 'package:logging/logging.dart';

import '../../../../../../base/gateway/database/daos/settings_dao.dart';
import 'models/weather_preferences_model.dart';

final class WeatherSettingsLocalDatasource {
  const WeatherSettingsLocalDatasource(this._settings);

  final SettingsDao _settings;

  static Object _asIs(Object json) => json;

  // Null when nothing is stored. A value of another shape is ignored with a warning, so the defaults apply instead of failing.
  static WeatherPreferencesModel? _preferencesOf(Object? json) {
    if (json == null) return null;
    if (json is! Map<String, Object?>) return _ignored(json.runtimeType);
    try {
      return WeatherPreferencesModel.fromJson(json);
    } on CheckedFromJsonException {
      return _ignored(CheckedFromJsonException);
    }
  }

  static WeatherPreferencesModel? _ignored(Type type) {
    _log.warning('Ignored unreadable value under $_preferencesKey ($type)');
    return null;
  }

  static const _preferencesKey = 'weather.preferences';

  static final _log = Logger('Weather');

  Future<WeatherPreferencesModel?> readPreferences() async => _preferencesOf(await _settings.read(_preferencesKey, _asIs));

  Stream<WeatherPreferencesModel?> watchPreferences() => _settings.watch(_preferencesKey, _asIs).map(_preferencesOf);

  Future<void> writePreferences(WeatherPreferencesModel preferences) => _settings.write(_preferencesKey, preferences.toJson());
}
