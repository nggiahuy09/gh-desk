import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../../base/extensions/stream_extension.dart';
import '../../../../../../di/di.dart';
import '../../../../../shared/helpers/bloc/gd_event_transformers.dart';
import '../../../../../shared/location/domain/entities/location_entity.dart';
import '../../../../../shared/location/domain/repositories/location_repo.dart';
import '../../../../../shared/location/domain/usecases/watch_city_uc.dart';
import '../../../domain/entities/weather_preferences_entity.dart';
import '../../../domain/entities/weather_refresh_interval_enum.dart';
import '../../../domain/entities/weather_temperature_unit_enum.dart';
import '../../../domain/repositories/weather_repo.dart';
import '../../../domain/usecases/save_weather_preferences_uc.dart';
import '../../../domain/usecases/watch_weather_preferences_uc.dart';

part 'weather_settings_event.dart';
part 'weather_settings_state.dart';

// Settings › Weather: the picked city, the unit and the refresh interval; a change is saved at once.
final class WeatherSettingsBloc extends Bloc<WeatherSettingsEvent, WeatherSettingsState> {
  WeatherSettingsBloc() : super(const WeatherSettingsLoadingState()) {
    on<_WeatherSettingsWatchEvent>(_watchEventHandler);
    on<WeatherSettingsChangeEvent>(_changeEventHandler, transformer: sequential());

    add(const _WeatherSettingsWatchEvent());
  }

  final _savePreferences = SaveWeatherPreferencesUseCase(getIt.get<WeatherRepository>());
  final _watchCity = WatchCityUseCase(getIt.get<LocationRepository>());
  final _watchPreferences = WatchWeatherPreferencesUseCase(getIt.get<WeatherRepository>());

  static final _log = Logger('Weather');

  // A failed read keeps what is shown (the defaults before the first good read).
  Future<void> _watchEventHandler(_WeatherSettingsWatchEvent event, Emitter<WeatherSettingsState> emit) => emit.forEach(
    _watchPreferences.execute(null).combineLatestWith(_watchCity.execute(null), (preferences, city) => (preferences, city)),
    onData: (values) {
      final (preferences, city) = values;
      final failure = preferences.getLeft().toNullable() ?? city.getLeft().toNullable();
      if (failure != null) {
        _log.severe('Weather settings failed to load', failure.error, failure.stackTrace);
        return WeatherSettingsLoadErrorState(city: state.city, preferences: state.preferences);
      }
      return WeatherSettingsLoadedState(city: city.toNullable(), preferences: preferences.getOrElse((_) => const WeatherPreferencesEntity()));
    },
  );

  // The saving state already shows the new choice, so a tap on the other control during the save sends it along instead
  // of the old one; changes are saved one after another. A failure goes back to what was shown before.
  // The saving state in between also lets a repeated failure reach the listener again.
  Future<void> _changeEventHandler(WeatherSettingsChangeEvent event, Emitter<WeatherSettingsState> emit) async {
    final previous = state.preferences;
    final preferences = WeatherPreferencesEntity(refreshInterval: event.refreshInterval, unit: event.unit);
    emit(WeatherSettingsSavingState(city: state.city, preferences: preferences));

    final result = await _savePreferences.execute(preferences);
    result.fold(
      (failure) {
        _log.severe('Saving weather settings failed', failure.error, failure.stackTrace);
        emit(WeatherSettingsSaveErrorState(city: state.city, preferences: previous));
      },
      (_) {
        _log.info('Weather unit ${event.unit.name}, refresh every ${event.refreshInterval.duration.inMinutes} min');
        emit(WeatherSettingsLoadedState(city: state.city, preferences: preferences));
      },
    );
  }
}
