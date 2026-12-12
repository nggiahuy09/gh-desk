import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/src/features/weather/domain/entities/weather_city_entity.dart';
import 'package:gh_deck/src/features/weather/presentation/blocs/city_search/city_search_bloc.dart';
import 'package:gh_deck/src/shared/location/domain/entities/location_entity.dart';

import '../../../../../../helpers/fake_weather_repo.dart';

const _daNang = WeatherCityEntity(name: 'Đà Nẵng', latitude: 16.06778, longitude: 108.22083, region: 'Việt Nam');
const _daNu = WeatherCityEntity(name: 'Da Nu', latitude: 17.03724, longitude: 97.3739, region: 'Mon State');
final _cause = StateError('cause');

// Longer than the bloc's typing pause.
const _afterPause = Duration(milliseconds: 350);

CitySearchBloc _openBloc() {
  final bloc = CitySearchBloc();
  addTearDown(bloc.close);
  return bloc;
}

Future<void> _type(CitySearchBloc bloc, String query) async {
  bloc.add(CitySearchQueryChangeEvent(languageCode: 'vi', query: query));
  await Future<void>.delayed(_afterPause);
}

void main() {
  late FakeLocationRepository location;
  late FakeWeatherRepository weather;

  setUp(() {
    location = FakeLocationRepository();
    weather = FakeWeatherRepository()..answerSearch(const Right([_daNang, _daNu]));
    registerWeatherRepositories(location: location, weather: weather);
  });

  test('shows the matches for what was typed, in the app language', () async {
    final bloc = _openBloc();

    await _type(bloc, 'Da N');

    expect(bloc.state, const CitySearchResultsState(results: [_daNang, _daNu]));
    expect(weather.searches, [('vi', 'Da N')]);
  });

  test('fast typing searches once, for the last text', () async {
    final bloc = _openBloc()
      ..add(const CitySearchQueryChangeEvent(languageCode: 'vi', query: 'Da'))
      ..add(const CitySearchQueryChangeEvent(languageCode: 'vi', query: 'Da '));

    await _type(bloc, 'Da N');

    expect(weather.searches, [('vi', 'Da N')]);
  });

  test('under two characters it goes back to idle without searching', () async {
    final bloc = _openBloc();
    await _type(bloc, 'Da N');

    await _type(bloc, 'D');

    expect(bloc.state, const CitySearchIdleState());
    expect(weather.searches, hasLength(1));
  });

  test('a failed search says whether the phone is offline', () async {
    final bloc = _openBloc();

    weather.answerSearch(Left(GDNetworkException(_cause, StackTrace.empty)));
    await _type(bloc, 'Da N');
    expect(bloc.state, const CitySearchErrorState(isOffline: true));

    weather.answerSearch(Left(GDServerException(_cause, StackTrace.empty)));
    await _type(bloc, 'Da Na');
    expect(bloc.state, const CitySearchErrorState(isOffline: false));
  });

  test('picking a city saves it by name and position, then says to go back', () async {
    final bloc = _openBloc();
    await _type(bloc, 'Da N');

    bloc.add(const CitySearchCityPickEvent(_daNang));
    await pumpEventQueue();

    expect(location.saves, [const CityLocationEntity(latitude: 16.06778, longitude: 108.22083, name: 'Đà Nẵng')]);
    expect(bloc.state, const CitySearchSavedState(results: [_daNang, _daNu]));
  });

  test('Use my location forgets the city, then says to go back', () async {
    final bloc = _openBloc()..add(const CitySearchDeviceLocationPickEvent());
    await pumpEventQueue();

    expect(location.saves, [null]);
    expect(bloc.state, const CitySearchSavedState(results: []));
  });

  test('a failed save keeps the matches and reaches the view each time', () async {
    location.answerSave(Left(GDUnknownException(_cause, StackTrace.empty)));
    final bloc = _openBloc();
    await _type(bloc, 'Da N');
    final states = <CitySearchState>[];
    final subscription = bloc.stream.listen(states.add);
    addTearDown(subscription.cancel);

    for (var attempt = 0; attempt < 2; attempt++) {
      bloc.add(const CitySearchCityPickEvent(_daNang));
      await pumpEventQueue();
    }

    expect(states, const [
      CitySearchSavingState(results: [_daNang, _daNu]),
      CitySearchSaveErrorState(results: [_daNang, _daNu]),
      CitySearchSavingState(results: [_daNang, _daNu]),
      CitySearchSaveErrorState(results: [_daNang, _daNu]),
    ]);
  });
}
