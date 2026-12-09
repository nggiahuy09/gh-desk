import 'package:logging/logging.dart';

import '../../../../../base/gateway/database/daos/settings_dao.dart';

final class LocaleLocalDatasource {
  const LocaleLocalDatasource(this._settings);

  final SettingsDao _settings;

  static const _key = 'app.locale';

  static Object _asIs(Object json) => json;

  // A stored value that is not a string is ignored, so the app follows the phone instead of failing to load.
  static String? _languageCodeOf(Object? value) {
    if (value is String?) return value;
    _log.warning('Ignored non-string value under $_key (${value.runtimeType})');
    return null;
  }

  static final _log = Logger('AppLocale');

  // Null when the user never picked a language or went back to the phone language.
  Stream<String?> watchLanguageCode() => _settings.watch(_key, _asIs).map(_languageCodeOf);

  // Null removes the key, so the app follows the phone language again.
  Future<void> writeLanguageCode(String? languageCode) async {
    if (languageCode == null) {
      await _settings.remove(_key);
    } else {
      await _settings.write(_key, languageCode);
    }
  }
}
