import '../../../../../../base/gateway/api/gd_api_client.dart';
import 'air_quality_resource.dart';
import 'city_search_resource.dart';
import 'models/air_quality_model.dart';
import 'models/city_search_model.dart';
import 'models/weather_forecast_model.dart';
import 'weather_forecast_resource.dart';

final class WeatherRemoteDatasource {
  const WeatherRemoteDatasource(this._client);

  final GDApiClient _client;

  Future<AirQualityModel> getAirQuality({required double latitude, required double longitude}) => _client.request(AirQualityResource(latitude: latitude, longitude: longitude));

  Future<WeatherForecastModel> getForecast({required double latitude, required double longitude}) =>
      _client.request(WeatherForecastResource(latitude: latitude, longitude: longitude));

  Future<CitySearchModel> searchCities({required String languageCode, required String query}) => _client.request(CitySearchResource(languageCode: languageCode, query: query));
}
