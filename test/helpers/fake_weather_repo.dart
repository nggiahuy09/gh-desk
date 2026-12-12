import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/weather/domain/entities/air_quality_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/current_weather_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_city_entity.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_condition_enum.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_preferences_entity.dart';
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

// Answers with the design weather until a test sets another answer; keeps the places, searches and saves it was asked for.
final class FakeWeatherRepository extends WeatherRepository {
  // Every answer set so far; the latest is the one given.
  final _airQualityAnswers = <Either<GDException, AirQualityEntity>>[Right(designAirQuality)];
  final _places = <(double, double)>[];
  final _preferenceChanges = StreamController<Either<GDException, WeatherPreferencesEntity>>.broadcast();
  final _saveAnswers = <Either<GDException, void>>[const Right(null)];
  final _savedPreferences = <WeatherPreferencesEntity>[];
  final _searchAnswers = <Either<GDException, List<WeatherCityEntity>>>[const Right([])];
  final _searches = <(String, String)>[];
  final _storedPreferences = <WeatherPreferencesEntity>[const WeatherPreferencesEntity()];
  final _weatherAnswers = <Either<GDException, CurrentWeatherEntity>>[Right(designWeather)];
  // While set, saves wait for it, so a test can act while a save is still running.
  Completer<void>? _saveGate;

  // The place of each weather request, in order.
  List<(double, double)> get places => List.unmodifiable(_places);

  List<WeatherPreferencesEntity> get savedPreferences => List.unmodifiable(_savedPreferences);

  // The language and query of each search, in order.
  List<(String, String)> get searches => List.unmodifiable(_searches);

  void answerAirQuality(Either<GDException, AirQualityEntity> answer) => _airQualityAnswers.add(answer);

  void answerSave(Either<GDException, void> answer) => _saveAnswers.add(answer);

  void answerSearch(Either<GDException, List<WeatherCityEntity>> answer) => _searchAnswers.add(answer);

  void answerWeather(Either<GDException, CurrentWeatherEntity> answer) => _weatherAnswers.add(answer);

  void emitPreferencesFailure(GDException failure) => _preferenceChanges.add(Left(failure));

  void holdSaves() => _saveGate = Completer<void>();

  void releaseSaves() {
    _saveGate?.complete();
    _saveGate = null;
  }

  @override
  Future<Either<GDException, AirQualityEntity>> getAirQuality({required double latitude, required double longitude}) async => _airQualityAnswers.last;

  @override
  Future<Either<GDException, CurrentWeatherEntity>> getCurrentWeather({required double latitude, required double longitude}) async {
    _places.add((latitude, longitude));
    return _weatherAnswers.last;
  }

  // A successful save is stored and sent to the watchers, as the settings table would.
  @override
  Future<Either<GDException, void>> savePreferences(WeatherPreferencesEntity preferences) async {
    _savedPreferences.add(preferences);
    await _saveGate?.future;
    final answer = _saveAnswers.last;
    if (answer.isRight()) {
      _storedPreferences.add(preferences);
      _preferenceChanges.add(Right(preferences));
    }
    return answer;
  }

  @override
  Future<Either<GDException, List<WeatherCityEntity>>> searchCities({required String languageCode, required String query}) async {
    _searches.add((languageCode, query));
    return _searchAnswers.last;
  }

  @override
  Stream<Either<GDException, WeatherPreferencesEntity>> watchPreferences() async* {
    yield Right(_storedPreferences.last);
    yield* _preferenceChanges.stream;
  }
}

// Answers with the design city until a test sets another answer; pending() never answers, so a screen stays loading.
// Saving a city or going back to the phone's position also changes what getLocation and watchCity give.
final class FakeLocationRepository extends LocationRepository {
  FakeLocationRepository() : _isPending = false;

  FakeLocationRepository.pending() : _isPending = true;

  // Every answer set so far; the latest is the one given.
  final _answers = <Either<GDException, LocationEntity>>[const Right(designLocation)];
  final _cityChanges = StreamController<Either<GDException, CityLocationEntity?>>.broadcast();
  final _saveAnswers = <Either<GDException, void>>[const Right(null)];
  // Each saved city, or null for each switch back to the phone's position.
  final _saves = <CityLocationEntity?>[];
  final bool _isPending;

  List<CityLocationEntity?> get saves => List.unmodifiable(_saves);

  void answer(Either<GDException, LocationEntity> answer) => _answers.add(answer);

  void answerSave(Either<GDException, void> answer) => _saveAnswers.add(answer);

  @override
  Future<Either<GDException, LocationEntity>> getLocation() => _isPending ? Completer<Either<GDException, LocationEntity>>().future : Future.value(_answers.last);

  @override
  Future<Either<GDException, void>> saveCity(CityLocationEntity city) async => _save(city, city);

  @override
  Future<Either<GDException, void>> useDeviceLocation() async => _save(null, DeviceLocationEntity(latitude: designLocation.latitude, longitude: designLocation.longitude));

  @override
  Stream<Either<GDException, CityLocationEntity?>> watchCity() async* {
    yield Right(switch (_answers.last) {
      Right(value: final CityLocationEntity city) => city,
      _ => null,
    });
    yield* _cityChanges.stream;
  }

  Either<GDException, void> _save(CityLocationEntity? city, LocationEntity location) {
    _saves.add(city);
    final answer = _saveAnswers.last;
    if (answer.isRight()) {
      _answers.add(Right(location));
      _cityChanges.add(Right(city));
    }
    return answer;
  }
}

// What GDInjection provides to the WeatherBloc on Home; reset after the test.
void registerWeatherRepositories({FakeLocationRepository? location, FakeWeatherRepository? weather}) {
  getIt
    ..registerSingleton<LocationRepository>(location ?? FakeLocationRepository())
    ..registerSingleton<WeatherRepository>(weather ?? FakeWeatherRepository());
  addTearDown(getIt.reset);
}
