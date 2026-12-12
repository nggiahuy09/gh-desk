import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/weather_city_entity.dart';
import '../repositories/weather_repo.dart';

final class SearchCitiesUseCase with GDUseCase<SearchCitiesInput, List<WeatherCityEntity>> {
  const SearchCitiesUseCase(this._repository);

  final WeatherRepository _repository;

  @override
  Future<Either<GDException, List<WeatherCityEntity>>> execute(SearchCitiesInput input) => _repository.searchCities(languageCode: input.languageCode, query: input.query);
}

final class SearchCitiesInput {
  const SearchCitiesInput({required this.languageCode, required this.query});

  // Open-Meteo returns nothing for a single character; two match exact names, three and more search loosely.
  static const minQueryLength = 2;

  // Names come back in this language (en or vi).
  final String languageCode;
  final String query;
}
