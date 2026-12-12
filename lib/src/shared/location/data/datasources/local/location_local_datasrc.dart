import 'package:json_annotation/json_annotation.dart';
import 'package:logging/logging.dart';

import '../../../../../../base/gateway/database/daos/settings_dao.dart';
import 'models/city_model.dart';

final class LocationLocalDatasource {
  const LocationLocalDatasource(this._settings);

  final SettingsDao _settings;

  static Object _asIs(Object json) => json;

  // Null when no city is picked. A stored value of another shape is ignored with a warning, so the phone's position is used instead of failing.
  static CityModel? _cityOf(Object? json) {
    if (json == null) return null;
    if (json is! Map<String, Object?>) return _ignored(json.runtimeType);
    try {
      return CityModel.fromJson(json);
    } on CheckedFromJsonException {
      return _ignored(CheckedFromJsonException);
    }
  }

  // The type only: an error message can quote the stored coordinates.
  static CityModel? _ignored(Type type) {
    _log.warning('Ignored unreadable value under $_cityKey ($type)');
    return null;
  }

  static const _cityKey = 'location.city';

  static final _log = Logger('Location');

  Future<CityModel?> readCity() async => _cityOf(await _settings.read(_cityKey, _asIs));

  Future<void> removeCity() async => _settings.remove(_cityKey);

  // The picked city now, then again on every change; null while none is picked.
  Stream<CityModel?> watchCity() => _settings.watch(_cityKey, _asIs).map(_cityOf);

  Future<void> writeCity(CityModel city) => _settings.write(_cityKey, city.toJson());
}
