part of 'city_search_bloc.dart';

// Every state carries the matches shown; a new search keeps the old ones until its answer comes.
@immutable
sealed class CitySearchState with Equatable {
  const CitySearchState({List<WeatherCityEntity> results = const []}) : _results = results;

  final List<WeatherCityEntity> _results;

  List<WeatherCityEntity> get results => List.unmodifiable(_results);

  @override
  List<Object?> get props => [_results];
}

// Nothing typed yet, or too little to search.
final class CitySearchIdleState extends CitySearchState {
  const CitySearchIdleState();
}

final class CitySearchLoadingState extends CitySearchState {
  const CitySearchLoadingState({required super.results});
}

// An empty list means nothing matched.
final class CitySearchResultsState extends CitySearchState {
  const CitySearchResultsState({required super.results});
}

final class CitySearchErrorState extends CitySearchState {
  const CitySearchErrorState({required this.isOffline});

  // Offline says to check the connection; anything else says the search is unavailable.
  final bool isOffline;

  @override
  List<Object?> get props => [...super.props, isOffline];
}

final class CitySearchSavingState extends CitySearchState {
  const CitySearchSavingState({required super.results});
}

// Navigation: the view goes back to Settings.
final class CitySearchSavedState extends CitySearchState {
  const CitySearchSavedState({required super.results});
}

// The matches stay; the view shows a brief error.
final class CitySearchSaveErrorState extends CitySearchState {
  const CitySearchSaveErrorState({required super.results});
}
