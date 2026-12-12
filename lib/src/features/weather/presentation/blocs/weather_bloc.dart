import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:logging/logging.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../di/di.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/location/domain/entities/location_entity.dart';
import '../../../../shared/location/domain/repositories/location_repo.dart';
import '../../../../shared/location/domain/usecases/get_location_uc.dart';
import '../../../clock/domain/entities/clock_precision_enum.dart';
import '../../../clock/domain/repositories/clock_repo.dart';
import '../../../clock/domain/usecases/watch_clock_uc.dart';
import '../../domain/entities/air_quality_entity.dart';
import '../../domain/entities/current_weather_entity.dart';
import '../../domain/repositories/weather_repo.dart';
import '../../domain/usecases/get_air_quality_uc.dart';
import '../../domain/usecases/get_current_weather_uc.dart';

part 'weather_event.dart';
part 'weather_state.dart';

// The weather on Home, refreshed when it opens, at every quarter hour and whenever the app comes back.
final class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc() : super(const WeatherLoadingState()) {
    on<_WeatherWatchEvent>(_watchEventHandler);

    add(const _WeatherWatchEvent());
  }

  final _getAirQuality = GetAirQualityUseCase(getIt.get<WeatherRepository>());
  final _getCurrentWeather = GetCurrentWeatherUseCase(getIt.get<WeatherRepository>());
  final _getLocation = GetLocationUseCase(getIt.get<LocationRepository>());
  final _watchClock = WatchClockUseCase(getIt.get<ClockRepository>());

  // The fetch time of the stale weather last logged, so each stale value is logged once.
  DateTime? _loggedStaleAt;

  static final _log = Logger('Weather');

  // Each tick refreshes once the refresh before it has finished, so two never run at once.
  Future<void> _watchEventHandler(_WeatherWatchEvent event, Emitter<WeatherState> emit) =>
      emit.forEach(_watchClock.execute(ClockPrecision.quarterHour).asyncMap(_stateAfterTick), onData: (state) => state);

  // A failed tick leaves the row as it is; the next one refreshes.
  Future<WeatherState> _stateAfterTick(Either<GDException, DateTime> tick) async => tick.fold((failure) {
    _log.warning('Weather refresh tick failed', failure.error, failure.stackTrace);
    return state;
  }, (_) => _refreshed());

  Future<WeatherState> _refreshed() async => (await _getLocation.execute(null)).fold<FutureOr<WeatherState>>(_failed, _weatherAt);

  // Weather and air quality are fetched together; failed air quality only leaves the AQI out.
  Future<WeatherState> _weatherAt(LocationEntity location) async {
    final place = WeatherPlaceInput(latitude: location.latitude, longitude: location.longitude);
    final (weather, airQuality) = await (_getCurrentWeather.execute(place), _getAirQuality.execute(place)).wait;
    return weather.fold(_failed, (weather) {
      _logIfStale(weather);
      return WeatherLoadedState(airQuality: airQuality.toNullable(), location: location, weather: weather);
    });
  }

  // A missing permission, location switched off or no network is expected on a desk display: warning; anything else severe.
  WeatherState _failed(GDException failure) {
    final level = failure is GDUnknownException ? Level.SEVERE : Level.WARNING;
    _log.log(level, 'Weather refresh failed (${failure.runtimeType})', failure.error, failure.stackTrace);
    return WeatherLoadErrorState(reason: WeatherErrorReason.fromFailure(failure));
  }

  void _logIfStale(CurrentWeatherEntity weather) {
    if (!weather.isStale || weather.fetchedAt == _loggedStaleAt) return;
    _loggedStaleAt = weather.fetchedAt;
    _log.warning('Showing the weather fetched at ${weather.fetchedAt.toIso8601String()}: the refresh failed');
  }
}
