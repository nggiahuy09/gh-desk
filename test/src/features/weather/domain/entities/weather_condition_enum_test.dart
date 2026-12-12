import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_condition_enum.dart';

// Every code in Open-Meteo's WMO weather code table, by the condition it maps to.
const Map<WeatherCondition, List<int>> _codesByCondition = {
  WeatherCondition.clear: [0],
  WeatherCondition.mainlyClear: [1],
  WeatherCondition.partlyCloudy: [2],
  WeatherCondition.overcast: [3],
  WeatherCondition.fog: [45, 48],
  WeatherCondition.drizzle: [51, 53, 55],
  WeatherCondition.rain: [61, 63, 65],
  WeatherCondition.freezingRain: [56, 57, 66, 67],
  WeatherCondition.rainShowers: [80, 81, 82],
  WeatherCondition.snow: [71, 73, 75, 77],
  WeatherCondition.snowShowers: [85, 86],
  WeatherCondition.thunderstorm: [95, 96, 99],
};

void main() {
  test('every WMO code Open-Meteo documents maps to its condition', () {
    for (final MapEntry(key: condition, value: codes) in _codesByCondition.entries) {
      for (final code in codes) {
        expect(WeatherCondition.fromRemote(code), condition, reason: 'code $code');
      }
    }
  });

  test('every condition but unknown has a code', () {
    expect(_codesByCondition.keys.toSet(), WeatherCondition.values.toSet().difference({WeatherCondition.unknown}));
  });

  test('a code outside the table is unknown', () {
    for (final code in [4, 50, 60, 100, 1000]) {
      expect(WeatherCondition.fromRemote(code), WeatherCondition.unknown, reason: 'code $code');
    }
  });
}
