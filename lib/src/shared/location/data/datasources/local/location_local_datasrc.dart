import 'package:logging/logging.dart';

import '../../../../../../base/gateway/database/daos/settings_dao.dart';
import 'models/city_model.dart';

final class LocationLocalDatasource {
  const LocationLocalDatasource(this._settings);

  final SettingsDao _settings;

  static Object _asIs(Object json) => json;

  static const _cityKey = 'location.city';

  static final _log = Logger('Location');

  // Null when no city is picked. A stored value of another shape is ignored, so the phone's position is used instead of failing.
  Future<CityModel?> readCity() async {
    final json = await _settings.read(_cityKey, _asIs);
    if (json == null) return null;
    try {
      return CityModel.fromJson(json as Map<String, Object?>);
    } on Object catch (error) {
      // The error type only: its message can quote the stored coordinates.
      _log.warning('Ignored unreadable value under $_cityKey (${error.runtimeType})');
      return null;
    }
  }

  Future<void> removeCity() async => _settings.remove(_cityKey);

  Future<void> writeCity(CityModel city) => _settings.write(_cityKey, city.toJson());
}
