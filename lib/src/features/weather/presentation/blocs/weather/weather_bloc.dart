import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:logging/logging.dart';

import '../../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../../base/extensions/stream_extension.dart';
import '../../../../../../di/di.dart';
import '../../../../../../l10n/gd_strings.dart';
import '../../../../../shared/location/domain/entities/location_entity.dart';
import '../../../../../shared/location/domain/repositories/location_repo.dart';
import '../../../../../shared/location/domain/usecases/get_location_uc.dart';
import '../../../../../shared/location/domain/usecases/watch_city_uc.dart';
import '../../../../clock/domain/entities/clock_precision_enum.dart';
import '../../../../clock/domain/repositories/clock_repo.dart';
import '../../../../clock/domain/usecases/watch_clock_uc.dart';
import '../../../domain/entities/air_quality_entity.dart';
import '../../../domain/entities/current_weather_entity.dart';
import '../../../domain/entities/weather_preferences_entity.dart';
import '../../../domain/entities/weather_temperature_unit_enum.dart';
import '../../../domain/repositories/weather_repo.dart';
import '../../../domain/usecases/get_air_quality_uc.dart';
import '../../../domain/usecases/get_current_weather_uc.dart';
import '../../../domain/usecases/watch_weather_preferences_uc.dart';

part 'weather_event.dart';
part 'weather_state.dart';

// The weather on Home, refreshed when it opens, at every quarter hour, whenever the app comes back and when Settings › Weather
// changes the city, the unit or the interval. The repository serves its cache until the chosen interval has passed.
final class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc() : super(const WeatherLoadingState()) {
    on<_WeatherWatchEvent>(_watchEventHandler);

    add(const _WeatherWatchEvent());
  }

  final _getAirQuality = GetAirQualityUseCase(getIt.get<WeatherRepository>());
  final _getCurrentWeather = GetCurrentWeatherUseCase(getIt.get<WeatherRepository>());
  final _getLocation = GetLocationUseCase(getIt.get<LocationRepository>());
  final _watchCity = WatchCityUseCase(getIt.get<LocationRepository>());
  final _watchClock = WatchClockUseCase(getIt.get<ClockRepository>());
  final _watchPreferences = WatchWeatherPreferencesUseCase(getIt.get<WeatherRepository>());

  // The fetch time of the stale weather last logged, so each stale value is logged once.
  DateTime? _loggedStaleAt;

  static final _log = Logger('Weather');

  // A refresh starts once the one before it has finished, so two never run at once.
  // The city only triggers a refresh: getLocation reads it again.
  Future<void> _watchEventHandler(_WeatherWatchEvent event, Emitter<WeatherState> emit) => emit.forEach(
    _watchClock
        .execute(ClockPrecision.quarterHour)
        .combineLatestWith(_watchPreferences.execute(null), (tick, preferences) => (tick, preferences))
        .combineLatestWith(_watchCity.execute(null), (trigger, _) => trigger)
        .unpaused
        .asyncMap(_stateAfterTrigger),
    onData: (state) => state,
  );

  // A failed tick leaves the row as it is; the next one refreshes. Unreadable preferences fall back to the defaults.
  Future<WeatherState> _stateAfterTrigger((Either<GDException, DateTime>, Either<GDException, WeatherPreferencesEntity>) trigger) async {
    final (tick, preferences) = trigger;
    if (tick.isLeft()) {
      final failure = tick.getLeft().toNullable();
      _log.warning('Weather refresh tick failed', failure?.error, failure?.stackTrace);
      return state;
    }
    final unit = preferences.fold((failure) {
      _log.warning('Weather preferences failed to load', failure.error, failure.stackTrace);
      return const WeatherPreferencesEntity().unit;
    }, (preferences) => preferences.unit);
    return _refreshed(unit);
  }

  Future<WeatherState> _refreshed(WeatherTemperatureUnit unit) async =>
      (await _getLocation.execute(null)).fold<FutureOr<WeatherState>>(_failed, (location) => _weatherAt(location, unit));

  // Weather and air quality are fetched together; failed air quality only leaves the AQI out.
  Future<WeatherState> _weatherAt(LocationEntity location, WeatherTemperatureUnit unit) async {
    final place = WeatherPlaceInput(latitude: location.latitude, longitude: location.longitude);
    final (weather, airQuality) = await (_getCurrentWeather.execute(place), _getAirQuality.execute(place)).wait;
    return weather.fold(_failed, (weather) {
      _logIfStale(weather);
      return WeatherLoadedState(airQuality: airQuality.toNullable(), location: location, weather: weather, unit: unit);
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
