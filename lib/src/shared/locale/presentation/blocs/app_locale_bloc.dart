import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../di/di.dart';
import '../../domain/entities/locale_preference_enum.dart';
import '../../domain/repositories/locale_repo.dart';
import '../../domain/usecases/set_locale_preference_uc.dart';
import '../../domain/usecases/watch_locale_preference_uc.dart';

part 'app_locale_event.dart';
part 'app_locale_state.dart';

// App-wide: provided above MaterialApp, which takes its locale from the preference.
final class AppLocaleBloc extends Bloc<AppLocaleEvent, AppLocaleState> {
  AppLocaleBloc() : super(const AppLocaleLoadingState()) {
    on<_AppLocaleWatchEvent>(_watchEventHandler);
    on<AppLocaleChangeEvent>(_changeEventHandler);

    add(const _AppLocaleWatchEvent());
  }

  final _setPreference = SetLocalePreferenceUseCase(getIt.get<LocaleRepository>());
  final _watchPreference = WatchLocalePreferenceUseCase(getIt.get<LocaleRepository>());

  static final _log = Logger('AppLocale');

  // A failed read keeps the last preference (the phone language before the first good read).
  Future<void> _watchEventHandler(_AppLocaleWatchEvent event, Emitter<AppLocaleState> emit) => emit.forEach(
    _watchPreference.execute(null),
    onData: (result) => result.fold(
      (failure) {
        _log.severe('App language failed to load', failure.error, failure.stackTrace);
        return AppLocaleLoadErrorState(preference: state.preference);
      },
      (preference) => AppLocaleLoadedState(preference: preference),
    ),
  );

  // The saving state in between lets a repeated failure reach the listener again.
  // A successful write is emitted here too: removing a key that was never stored may not wake the watch.
  Future<void> _changeEventHandler(AppLocaleChangeEvent event, Emitter<AppLocaleState> emit) async {
    emit(AppLocaleSavingState(preference: state.preference));

    final result = await _setPreference.execute(event.preference);
    result.fold(
      (failure) {
        _log.severe('Saving app language ${event.preference.name} failed', failure.error, failure.stackTrace);
        emit(AppLocaleChangeErrorState(preference: state.preference));
      },
      (_) {
        _log.info('App language set to ${event.preference.name}');
        emit(AppLocaleLoadedState(preference: event.preference));
      },
    );
  }
}
