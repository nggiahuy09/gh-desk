part of 'app_locale_bloc.dart';

// Every state carries the preference the app shows; it is system until the first read.
@immutable
sealed class AppLocaleState with Equatable {
  const AppLocaleState({required this.preference});

  final LocalePreference preference;

  @override
  List<Object?> get props => [preference];
}

// Before the first read the app shows nothing, so it never flashes the phone language first.
final class AppLocaleLoadingState extends AppLocaleState {
  const AppLocaleLoadingState() : super(preference: LocalePreference.system);
}

final class AppLocaleLoadedState extends AppLocaleState {
  const AppLocaleLoadedState({required super.preference});
}

final class AppLocaleLoadErrorState extends AppLocaleState {
  const AppLocaleLoadErrorState({required super.preference});
}

final class AppLocaleSavingState extends AppLocaleState {
  const AppLocaleSavingState({required super.preference});
}

// The preference stays as it was; Settings shows a brief error.
final class AppLocaleChangeErrorState extends AppLocaleState {
  const AppLocaleChangeErrorState({required super.preference});
}
