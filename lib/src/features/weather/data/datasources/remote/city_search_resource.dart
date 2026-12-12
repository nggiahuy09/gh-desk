import '../../../../../../base/gateway/api/gd_api_resource.dart';
import 'models/city_search_model.dart';

// Cities whose name matches what the user typed, named in the app language; Open-Meteo serves search from its own host.
final class CitySearchResource extends GDApiResource<CitySearchModel> {
  const CitySearchResource({required String languageCode, required String query}) : _languageCode = languageCode, _query = query;

  final String _languageCode;
  final String _query;

  // Enough to fill the chip row; Open-Meteo allows up to 100.
  static const _count = 10;

  @override
  String get description => 'City search';

  @override
  Map<String, Object?> get queryParameters => {'name': _query, 'count': _count, 'language': _languageCode, 'format': 'json'};

  @override
  String get url => 'https://geocoding-api.open-meteo.com/v1/search';

  @override
  CitySearchModel parse(Object? data) => CitySearchModel.fromJson(GDApiResource.jsonObjectOf(data));
}
