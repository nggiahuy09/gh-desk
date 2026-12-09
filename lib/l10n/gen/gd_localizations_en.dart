// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'gd_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class GDLocalizationsEn extends GDLocalizations {
  GDLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'GH Deck';

  @override
  String get appTagline => 'Turns an old phone into a desk display.';

  @override
  String get appUnknownError => 'Something went wrong. Please try again.';

  @override
  String get homeSettingsAction => 'Settings';

  @override
  String get settingsBackAction => 'Dashboard';

  @override
  String get settingsModulesNavLabel => 'Modules';

  @override
  String get settingsModulesTitle => 'Modules';

  @override
  String settingsModulesSummary(int active, int total) {
    return '$active of $total on · off = no service, no page';
  }

  @override
  String settingsModuleBlockedLabel(String module) {
    return 'Turn on $module first';
  }

  @override
  String get settingsModulesEmptyBody => 'No modules yet.';

  @override
  String get settingsModulesLoadError => 'Couldn\'t load the modules. Please try again.';

  @override
  String get settingsModuleToggleError => 'Couldn\'t save the change. Please try again.';
}
