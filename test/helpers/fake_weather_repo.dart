import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/weather/domain/entities/air_quality_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/current_weather_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_condition_enum.dart';
import 'package:gh_deck/src/features/weather/domain/repositories/weather_repo.dart';
import 'package:gh_deck/src/shared/location/domain/entities/location_entity.dart';
import 'package:gh_deck/src/shared/location/domain/repositories/location_repo.dart';

import 'fake_clock_repo.dart';

// The weather drawn on the design canvas: 27°, partly cloudy in Hà Nội, AQI 86.
const designLocation = CityLocationEntity(latitude: 21.03, longitude: 105.85, name: 'Hà Nội');
final CurrentWeatherEntity designWeather = CurrentWeatherEntity(
  condition: WeatherCondition.partlyCloudy,
  fetchedAt: designNow,
  temperatureCelsius: 27.0,
  isDay: true,
  isStale: false,
);
final AirQualityEntity designAirQuality = AirQualityEntity(designNow, 86, isStale: false);

// Answers with the design weather until a test sets another answer; keeps the places it was asked for.
final class FakeWeatherRepository extends WeatherRepository {
  // Every answer set so far; the latest is the one given.
  final _airQualityAnswers = <Either<GDException, AirQualityEntity>>[Right(designAirQuality)];
  final _places = <(double, double)>[];
  final _weatherAnswers = <Either<GDException, CurrentWeatherEntity>>[Right(designWeather)];

  // The place of each weather request, in order.
  List<(double, double)> get places => List.unmodifiable(_places);

  void answerAirQuality(Either<GDException, AirQualityEntity> answer) => _airQualityAnswers.add(answer);

  void answerWeather(Either<GDException, CurrentWeatherEntity> answer) => _weatherAnswers.add(answer);

  @override
  Future<Either<GDException, AirQualityEntity>> getAirQuality({required double latitude, required double longitude}) async => _airQualityAnswers.last;

  @override
  Future<Either<GDException, CurrentWeatherEntity>> getCurrentWeather({required double latitude, required double longitude}) async {
    _places.add((latitude, longitude));
    return _weatherAnswers.last;
  }
}

// Answers with the design city until a test sets another answer; pending() never answers, so a screen stays loading.
final class FakeLocationRepository extends LocationRepository {
  FakeLocationRepository() : _isPending = false;

  FakeLocationRepository.pending() : _isPending = true;

  // Every answer set so far; the latest is the one given.
  final _answers = <Either<GDException, LocationEntity>>[const Right(designLocation)];
  final bool _isPending;

  void answer(Either<GDException, LocationEntity> answer) => _answers.add(answer);

  @override
  Future<Either<GDException, LocationEntity>> getLocation() => _isPending ? Completer<Either<GDException, LocationEntity>>().future : Future.value(_answers.last);

  @override
  Future<Either<GDException, void>> saveCity(CityLocationEntity city) async => const Right(null);

  @override
  Future<Either<GDException, void>> useDeviceLocation() async => const Right(null);
}

// What GDInjection provides to the WeatherBloc on Home; reset after the test.
void registerWeatherRepositories({FakeLocationRepository? location, FakeWeatherRepository? weather}) {
  getIt
    ..registerSingleton<LocationRepository>(location ?? FakeLocationRepository())
    ..registerSingleton<WeatherRepository>(weather ?? FakeWeatherRepository());
  addTearDown(getIt.reset);
}
