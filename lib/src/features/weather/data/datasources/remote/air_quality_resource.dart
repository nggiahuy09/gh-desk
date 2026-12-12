import '../../../../../../base/gateway/api/gd_api_resource.dart';
import 'models/air_quality_model.dart';

// The current US AQI at one place; Open-Meteo serves air quality from its own host.
final class AirQualityResource extends GDApiResource<AirQualityModel> {
  const AirQualityResource({required double latitude, required double longitude}) : _latitude = latitude, _longitude = longitude;

  final double _latitude;
  final double _longitude;

  @override
  String get description => 'Air quality, current US AQI';

  @override
  Map<String, Object?> get queryParameters => {'latitude': _latitude, 'longitude': _longitude, 'current': 'us_aqi'};

  @override
  String get url => 'https://air-quality-api.open-meteo.com/v1/air-quality';

  @override
  AirQualityModel parse(Object? data) => AirQualityModel.fromJson(GDApiResource.jsonObjectOf(data));
}
