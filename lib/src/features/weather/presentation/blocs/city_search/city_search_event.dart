part of 'city_search_bloc.dart';

@immutable
sealed class CitySearchEvent {
  const CitySearchEvent();
}

final class CitySearchQueryChangeEvent extends CitySearchEvent {
  const CitySearchQueryChangeEvent({required this.languageCode, required this.query});

  // Names come back in the app language.
  final String languageCode;
  final String query;
}

final class CitySearchCityPickEvent extends CitySearchEvent {
  const CitySearchCityPickEvent(this.city);

  final WeatherCityEntity city;
}

final class CitySearchDeviceLocationPickEvent extends CitySearchEvent {
  const CitySearchDeviceLocationPickEvent();
}
