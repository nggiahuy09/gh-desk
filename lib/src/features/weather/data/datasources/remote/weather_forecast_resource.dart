import '../../../../../../base/gateway/api/gd_api_resource.dart';
import 'models/weather_forecast_model.dart';

// Current conditions at one place. Always in Celsius: the unit the user picks applies when it is shown, so changing it needs no new fetch.
final class WeatherForecastResource extends GDApiResource<WeatherForecastModel> {
  const WeatherForecastResource({required double latitude, required double longitude}) : _latitude = latitude, _longitude = longitude;

  final double _latitude;
  final double _longitude;

  @override
  String get description => 'Weather forecast, current conditions';

  @override
  Map<String, Object?> get queryParameters => {'latitude': _latitude, 'longitude': _longitude, 'current': 'temperature_2m,weather_code,is_day'};

  @override
  String get url => 'https://api.open-meteo.com/v1/forecast';

  @override
  WeatherForecastModel parse(Object? data) => WeatherForecastModel.fromJson(GDApiResource.jsonObjectOf(data));
}
