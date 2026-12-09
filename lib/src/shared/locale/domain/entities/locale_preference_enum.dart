// The app language picked in Settings › Display; system follows the phone language.
enum LocalePreference {
  system(null),
  english('en'),
  vietnamese('vi');

  const LocalePreference(this.languageCode);

  final String? languageCode;

  // No stored code, or one the app does not ship, follows the phone.
  static LocalePreference fromLanguageCode(String? languageCode) => values.firstWhere((preference) => preference.languageCode == languageCode, orElse: () => system);
}
