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
