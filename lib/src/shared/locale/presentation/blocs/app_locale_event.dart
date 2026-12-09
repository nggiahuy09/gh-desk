part of 'app_locale_bloc.dart';

@immutable
sealed class AppLocaleEvent {
  const AppLocaleEvent();
}

final class _AppLocaleWatchEvent extends AppLocaleEvent {
  const _AppLocaleWatchEvent();
}

final class AppLocaleChangeEvent extends AppLocaleEvent {
  const AppLocaleChangeEvent(this.preference);

  final LocalePreference preference;
}
