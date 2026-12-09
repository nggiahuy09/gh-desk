import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'gd_localizations_en.dart';
import 'gd_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of GDLocalizations
/// returned by `GDLocalizations.of(context)`.
///
/// Applications need to include `GDLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/gd_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: GDLocalizations.localizationsDelegates,
///   supportedLocales: GDLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the GDLocalizations.supportedLocales
/// property.
abstract class GDLocalizations {
  GDLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static GDLocalizations of(BuildContext context) {
    return Localizations.of<GDLocalizations>(context, GDLocalizations)!;
  }

  static const LocalizationsDelegate<GDLocalizations> delegate = _GDLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('vi')];

  /// App name in the task switcher and on the placeholder home. Brand name, never translated.
  ///
  /// In en, this message translates to:
  /// **'GH Deck'**
  String get appTitle;

  /// One-line description of what the app does, shown under the app name.
  ///
  /// In en, this message translates to:
  /// **'Turns an old phone into a desk display.'**
  String get appTagline;

  /// Shown when an action fails for a reason the app does not recognise.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get appUnknownError;

  /// A duration under an hour, e.g. 52m. m is the short unit for minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String appDurationMinutes(int minutes);

  /// A duration of whole hours, e.g. 2h. h is the short unit for hours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String appDurationHours(int hours);

  /// A duration under a day, e.g. 1h 52m.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String appDurationHoursMinutes(int hours, int minutes);

  /// A duration of whole days, e.g. 3d. d is the short unit for days.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String appDurationDays(int days);

  /// A duration of a day or more, e.g. 3d 4h.
  ///
  /// In en, this message translates to:
  /// **'{days}d {hours}h'**
  String appDurationDaysHours(int days, int hours);

  /// Tooltip and screen-reader label of the gear button on the home screen that opens Settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeSettingsAction;

  /// First item of the Settings side menu; goes back to the dashboard (home screen).
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get settingsBackAction;

  /// Settings side menu item for the list of features the user can switch on and off.
  ///
  /// In en, this message translates to:
  /// **'Modules'**
  String get settingsModulesNavLabel;

  /// Heading of the Settings section listing every feature with an on/off switch.
  ///
  /// In en, this message translates to:
  /// **'Modules'**
  String get settingsModulesTitle;

  /// Line under the Modules heading: how many features are running, and what switching one off does.
  ///
  /// In en, this message translates to:
  /// **'{active} of {total} on · off = no service, no page'**
  String settingsModulesSummary(int active, int total);

  /// Shown under a feature that cannot run because a feature it needs is off; module is that other feature's name.
  ///
  /// In en, this message translates to:
  /// **'Turn on {module} first'**
  String settingsModuleBlockedLabel(String module);

  /// Shown in the Modules section when the app has no switchable features.
  ///
  /// In en, this message translates to:
  /// **'No modules yet.'**
  String get settingsModulesEmptyBody;

  /// Shown in the Modules section when the on/off states cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the modules. Please try again.'**
  String get settingsModulesLoadError;

  /// Brief message after switching a feature on or off fails to save.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the change. Please try again.'**
  String get settingsModuleToggleError;

  /// Settings side menu item for screen and language options.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get settingsDisplayNavLabel;

  /// Heading of the Settings section with screen and language options.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get settingsDisplayTitle;

  /// Label above the choice of app language in Settings › Display.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageLabel;

  /// Language choice that follows the phone language. Short: it shares a row with EN and VI.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsLanguageSystemLabel;

  /// Language choice for English, shown as its two-letter code in every language.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get settingsLanguageEnglishLabel;

  /// Language choice for Vietnamese, shown as its two-letter code in every language.
  ///
  /// In en, this message translates to:
  /// **'VI'**
  String get settingsLanguageVietnameseLabel;

  /// Brief message after picking a language fails to save.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the language. Please try again.'**
  String get settingsLanguageSaveError;
}

class _GDLocalizationsDelegate extends LocalizationsDelegate<GDLocalizations> {
  const _GDLocalizationsDelegate();

  @override
  Future<GDLocalizations> load(Locale locale) {
    return SynchronousFuture<GDLocalizations>(lookupGDLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_GDLocalizationsDelegate old) => false;
}

GDLocalizations lookupGDLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return GDLocalizationsEn();
    case 'vi':
      return GDLocalizationsVi();
  }

  throw FlutterError(
    'GDLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
