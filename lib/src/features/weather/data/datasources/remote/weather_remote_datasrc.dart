import '../../../../../../base/gateway/api/gd_api_client.dart';
import 'models/weather_forecast_model.dart';
import 'weather_forecast_resource.dart';

final class WeatherRemoteDatasource {
  const WeatherRemoteDatasource(this._client);

  final GDApiClient _client;

  Future<WeatherForecastModel> getForecast({required double latitude, required double longitude}) =>
      _client.request(WeatherForecastResource(latitude: latitude, longitude: longitude));
}
