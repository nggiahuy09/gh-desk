import 'package:json_annotation/json_annotation.dart';
import 'package:logging/logging.dart';

import '../../../../../../base/gateway/database/gd_database.dart';
import 'models/water_preferences_model.dart';

final class WaterLocalDatasource {
  const WaterLocalDatasource(this._database);

  final GDDatabase _database;

  static Object _asIs(Object json) => json;

  // Null when nothing is stored. A value of another shape is ignored with a warning, so the defaults apply instead of failing.
  static WaterPreferencesModel? _preferencesOf(Object? json) {
    if (json == null) return null;
    if (json is! Map<String, Object?>) return _ignored(json.runtimeType);
    try {
      return WaterPreferencesModel.fromJson(json);
    } on CheckedFromJsonException {
      return _ignored(CheckedFromJsonException);
    }
  }

  static WaterPreferencesModel? _ignored(Type type) {
    _log.warning('Ignored unreadable value under $_preferencesKey ($type)');
    return null;
  }

  // Logged here because the total still shows without the latest glass or the preferences, so no bloc sees these failures.
  static Never _latestFailed(Object error, StackTrace stackTrace) {
    _log.warning('Latest glass failed to load', error, stackTrace);
    Error.throwWithStackTrace(error, stackTrace);
  }

  static Never _preferencesFailed(Object error, StackTrace stackTrace) {
    _log.warning('Water preferences failed to load', error, stackTrace);
    Error.throwWithStackTrace(error, stackTrace);
  }

  static const _preferencesKey = 'water.preferences';

  static final _log = Logger('Water');

  Future<int> add(int ml, DateTime at) => _database.waterLogsDao.add(ml, at);

  Future<bool> remove(int id) => _database.waterLogsDao.remove(id);

  Stream<WaterLogRow?> watchLatest({required DateTime from, required DateTime to}) => _database.waterLogsDao.watchLatest(from: from, to: to).handleError(_latestFailed);

  Stream<WaterPreferencesModel?> watchPreferences() => _database.settingsDao.watch(_preferencesKey, _asIs).map(_preferencesOf).handleError(_preferencesFailed);

  Stream<int> watchTotalMl({required DateTime from, required DateTime to}) => _database.waterLogsDao.watchTotalMl(from: from, to: to);

  Future<void> writePreferences(WaterPreferencesModel preferences) => _database.settingsDao.write(_preferencesKey, preferences.toJson());
}
