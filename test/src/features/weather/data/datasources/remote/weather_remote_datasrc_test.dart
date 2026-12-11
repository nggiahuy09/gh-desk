import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/gateway/api/gd_api_client.dart';
import 'package:gh_deck/src/features/weather/data/datasources/remote/models/weather_forecast_model.dart';
import 'package:gh_deck/src/features/weather/data/datasources/remote/weather_remote_datasrc.dart';

import '../../../../../../helpers/fake_http_adapter.dart';

// A real Open-Meteo answer for central Hà Nội, 11 December 2026.
final String _fixture = File('test/src/features/weather/data/datasources/remote/fixtures/forecast_current.json').readAsStringSync();

WeatherRemoteDatasource _datasourceWith(FakeHttpAdapter adapter) => WeatherRemoteDatasource(GDApiClient(Dio()..httpClientAdapter = adapter));

Future<WeatherForecastModel> _getForecast(FakeHttpAdapter adapter) => _datasourceWith(adapter).getForecast(latitude: 21.0285, longitude: 105.8542);

String _withCurrent(String current) => '{"latitude": 21.05, "longitude": 105.9, "current": $current}';

void main() {
  test('the fixture parses to the current temperature, weather code and daylight', () async {
    expect(
      await _getForecast(FakeHttpAdapter.respond(_fixture)),
      const WeatherForecastModel(WeatherCurrentModel(temperatureCelsius: 20.2, weatherCode: 3, isDay: true)),
    );
  });

  test('asks the forecast endpoint for the current block at the given place, in default units', () async {
    final adapter = FakeHttpAdapter.respond(_fixture);

    await _getForecast(adapter);

    final uri = adapter.requests.single.uri;
    expect(uri.replace(query: ''), Uri.parse('https://api.open-meteo.com/v1/forecast?'));
    expect(uri.queryParameters, {'latitude': '21.0285', 'longitude': '105.8542', 'current': 'temperature_2m,weather_code,is_day'});
  });

  test('a whole-degree temperature and night time parse too', () async {
    final adapter = FakeHttpAdapter.respond(_withCurrent('{"temperature_2m": 27, "weather_code": 0, "is_day": 0}'));

    expect(await _getForecast(adapter), const WeatherForecastModel(WeatherCurrentModel(temperatureCelsius: 27.0, weatherCode: 0, isDay: false)));
  });

  test('toJson reads back as the same model, as the cache stores it', () async {
    final model = await _getForecast(FakeHttpAdapter.respond(_fixture));

    expect(WeatherForecastModel.fromJson(jsonDecode(jsonEncode(model.toJson())) as Map<String, Object?>), model);
  });

  group('a body that cannot be read fails as GDServerException', () {
    final bodies = {
      'no current block': '{"latitude": 21.05, "longitude": 105.9}',
      'a current block that is not an object': _withCurrent('[]'),
      'a missing field': _withCurrent('{"temperature_2m": 20.2, "weather_code": 3}'),
      'a temperature as text': _withCurrent('{"temperature_2m": "20.2", "weather_code": 3, "is_day": 1}'),
      'is_day outside 0 and 1': _withCurrent('{"temperature_2m": 20.2, "weather_code": 3, "is_day": 2}'),
      'a null temperature': _withCurrent('{"temperature_2m": null, "weather_code": 3, "is_day": 1}'),
      'an empty body': '',
      'a JSON list': '[]',
    };
    for (final MapEntry(key: name, value: body) in bodies.entries) {
      test('with $name', () async {
        await expectLater(_getForecast(FakeHttpAdapter.respond(body)), throwsA(isA<GDServerException>()));
      });
    }
  });

  test('an Open-Meteo error answer fails as GDServerException', () async {
    final adapter = FakeHttpAdapter.respond('{"error": true, "reason": "Latitude must be in range of -90 to 90°. Given: 200.0."}', statusCode: 400);

    await expectLater(_getForecast(adapter), throwsA(isA<GDServerException>()));
  });

  test('no network fails as GDNetworkException', () async {
    final adapter = FakeHttpAdapter.fail(const SocketException('Failed host lookup: api.open-meteo.com'));

    await expectLater(_getForecast(adapter), throwsA(isA<GDNetworkException>()));
  });
}
