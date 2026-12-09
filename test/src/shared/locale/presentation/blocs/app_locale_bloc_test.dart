import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/src/shared/locale/domain/entities/locale_preference_enum.dart';
import 'package:gh_deck/src/shared/locale/presentation/blocs/app_locale_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../helpers/fake_locale_repo.dart';
import '../../../../../helpers/log_capture.dart';

final _failure = GDUnknownException(StateError('disk'), StackTrace.empty);

void main() {
  AppLocaleBloc createBloc(FakeLocaleRepository repository) {
    registerLocaleRepository(repository);
    final bloc = AppLocaleBloc();
    addTearDown(bloc.close);
    return bloc;
  }

  test('starts loading, then shows the stored preference', () async {
    final bloc = createBloc(FakeLocaleRepository(stored: LocalePreference.vietnamese));

    expect(bloc.state, const AppLocaleLoadingState());
    expect(await bloc.stream.first, const AppLocaleLoadedState(preference: LocalePreference.vietnamese));
  });

  test('a change is stored, shown at once, and logged', () async {
    final records = captureLogs();
    final repository = FakeLocaleRepository();
    final bloc = createBloc(repository);
    await bloc.stream.first;
    final states = expectLater(
      bloc.stream,
      emitsInOrder(const [
        AppLocaleSavingState(preference: LocalePreference.system),
        AppLocaleLoadedState(preference: LocalePreference.english),
      ]),
    );

    bloc.add(const AppLocaleChangeEvent(LocalePreference.english));

    await states;
    expect(repository.writes, [LocalePreference.english]);
    expect(records.map((record) => record.message), contains('App language set to english'));
  });

  test('a failed change keeps the preference and reports an error each time it fails', () async {
    final records = captureLogs();
    final repository = FakeLocaleRepository(stored: LocalePreference.english, writeFailure: _failure);
    final bloc = createBloc(repository);
    await bloc.stream.first;
    final states = expectLater(
      bloc.stream,
      emitsInOrder(const [
        AppLocaleSavingState(preference: LocalePreference.english),
        AppLocaleChangeErrorState(preference: LocalePreference.english),
        AppLocaleSavingState(preference: LocalePreference.english),
        AppLocaleChangeErrorState(preference: LocalePreference.english),
      ]),
    );

    bloc.add(const AppLocaleChangeEvent(LocalePreference.vietnamese));
    await pumpEventQueue();
    bloc.add(const AppLocaleChangeEvent(LocalePreference.vietnamese));

    await states;
    expect(repository.writes, [LocalePreference.vietnamese, LocalePreference.vietnamese]);
    final record = records.firstWhere((record) => record.level == Level.SEVERE);
    expect(record.message, 'Saving app language vietnamese failed');
    expect(record.error, _failure.error);
  });

  test('a failed read keeps the last preference and is logged', () async {
    final records = captureLogs();
    final repository = FakeLocaleRepository(stored: LocalePreference.vietnamese);
    final bloc = createBloc(repository);
    await bloc.stream.first;
    await pumpEventQueue();

    repository.emitFailure(_failure);

    expect(await bloc.stream.first, const AppLocaleLoadErrorState(preference: LocalePreference.vietnamese));
    expect(records.singleWhere((record) => record.level == Level.SEVERE).message, 'App language failed to load');
  });
}
