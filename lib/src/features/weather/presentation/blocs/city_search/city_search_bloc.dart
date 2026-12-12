import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../../di/di.dart';
import '../../../../../shared/helpers/bloc/gd_event_transformers.dart';
import '../../../../../shared/location/domain/entities/location_entity.dart';
import '../../../../../shared/location/domain/repositories/location_repo.dart';
import '../../../../../shared/location/domain/usecases/save_city_uc.dart';
import '../../../../../shared/location/domain/usecases/use_device_location_uc.dart';
import '../../../domain/entities/weather_city_entity.dart';
import '../../../domain/repositories/weather_repo.dart';
import '../../../domain/usecases/search_cities_uc.dart';

part 'city_search_event.dart';
part 'city_search_state.dart';

// The city search in Settings: matches as the user types, then the pick (a city or the phone's position) is saved.
final class CitySearchBloc extends Bloc<CitySearchEvent, CitySearchState> {
  CitySearchBloc() : super(const CitySearchIdleState()) {
    on<CitySearchQueryChangeEvent>(_queryChangeEventHandler, transformer: debounceRestartable(_typingPause));
    on<CitySearchCityPickEvent>(_cityPickEventHandler);
    on<CitySearchDeviceLocationPickEvent>(_deviceLocationPickEventHandler);
  }

  final _saveCity = SaveCityUseCase(getIt.get<LocationRepository>());
  final _searchCities = SearchCitiesUseCase(getIt.get<WeatherRepository>());
  final _useDeviceLocation = UseDeviceLocationUseCase(getIt.get<LocationRepository>());

  // Long enough to skip the letters of a word being typed, short enough to feel live.
  static const _typingPause = Duration(milliseconds: 300);

  static final _log = Logger('Weather');

  // The query is never logged: it can name where the user lives.
  Future<void> _queryChangeEventHandler(CitySearchQueryChangeEvent event, Emitter<CitySearchState> emit) async {
    if (event.query.trim().length < SearchCitiesInput.minQueryLength) {
      emit(const CitySearchIdleState());
      return;
    }
    emit(CitySearchLoadingState(results: state.results));

    final result = await _searchCities.execute(SearchCitiesInput(languageCode: event.languageCode, query: event.query));
    result.fold(
      (failure) {
        _log.warning('City search failed (${failure.runtimeType})', failure.error, failure.stackTrace);
        emit(CitySearchErrorState(isOffline: failure is GDNetworkException));
      },
      (cities) => emit(CitySearchResultsState(results: cities)),
    );
  }

  Future<void> _cityPickEventHandler(CitySearchCityPickEvent event, Emitter<CitySearchState> emit) async {
    final city = event.city;
    emit(CitySearchSavingState(results: state.results));
    final result = await _saveCity.execute(CityLocationEntity(latitude: city.latitude, longitude: city.longitude, name: city.name));
    _emitSaved(result.getLeft().toNullable(), emit);
  }

  Future<void> _deviceLocationPickEventHandler(CitySearchDeviceLocationPickEvent event, Emitter<CitySearchState> emit) async {
    emit(CitySearchSavingState(results: state.results));
    final result = await _useDeviceLocation.execute(null);
    _emitSaved(result.getLeft().toNullable(), emit);
  }

  // The saving state before it lets a repeated failure reach the listener again.
  void _emitSaved(GDException? failure, Emitter<CitySearchState> emit) {
    if (failure == null) {
      _log.info('Weather place changed');
      emit(CitySearchSavedState(results: state.results));
      return;
    }
    _log.severe('Saving the weather place failed', failure.error, failure.stackTrace);
    emit(CitySearchSaveErrorState(results: state.results));
  }
}
