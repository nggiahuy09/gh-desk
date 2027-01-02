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

  /// App name in the task switcher. Brand name, never translated.
  ///
  /// In en, this message translates to:
  /// **'GH Deck'**
  String get appTitle;

  /// Shown when an action fails for a reason the app does not recognise.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get appUnknownError;

  /// Generic message when a request fails because the phone is offline, the connection dropped or it timed out.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect. Check the internet connection and try again.'**
  String get appNetworkError;

  /// Generic message when an online service answers with an error or with data the app cannot read.
  ///
  /// In en, this message translates to:
  /// **'The service isn\'t responding right now. Please try again later.'**
  String get appServerError;

  /// Shown when the weather needs the phone's location but the location permission is not granted.
  ///
  /// In en, this message translates to:
  /// **'Allow location access, or choose a city in Settings.'**
  String get appLocationPermissionError;

  /// Shown when the weather needs the phone's location but location is switched off in the phone settings.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off. Turn it on, or choose a city in Settings.'**
  String get appLocationServiceError;

  /// Shown when the phone cannot get a location fix in time and has no earlier one.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find where you are. Try again, or choose a city in Settings.'**
  String get appLocationUnavailableError;

  /// Shown when the mobile data used is needed but Android's usage access permission is not granted.
  ///
  /// In en, this message translates to:
  /// **'Allow usage access in the phone settings to see mobile data.'**
  String get appUsageAccessError;

  /// Shown when the hotspot cannot be switched because the app's accessibility service is off.
  ///
  /// In en, this message translates to:
  /// **'Switch on GH Deck in the phone\'s Accessibility settings to use the hotspot button.'**
  String get appHotspotAccessError;

  /// Shown when the hotspot stayed as it was after the app tried to switch it.
  ///
  /// In en, this message translates to:
  /// **'The hotspot didn\'t change. Please try again.'**
  String get appHotspotNotChangedError;

  /// Shown when the hotspot cannot be switched because the phone is locked.
  ///
  /// In en, this message translates to:
  /// **'Unlock the phone, then try again.'**
  String get appHotspotPhoneLockedError;

  /// Shown when system Settings has disabled its hotspot switch, usually because Data Saver is on. Data Saver is named as Android names it.
  ///
  /// In en, this message translates to:
  /// **'The phone won\'t let the hotspot be switched right now. If Data Saver is on, turn it off.'**
  String get appHotspotSwitchLockedError;

  /// Shown when the phone has no hotspot page the app can use.
  ///
  /// In en, this message translates to:
  /// **'GH Deck can\'t switch the hotspot on this phone.'**
  String get appHotspotUnavailableError;

  /// An amount of data below 1 GB, e.g. 350 MB; the number is already formatted. The unit is not translated.
  ///
  /// In en, this message translates to:
  /// **'{amount} MB'**
  String appDataMegabytes(String amount);

  /// An amount of data from 1 GB, e.g. 1.4 GB; the number is already formatted. The unit is not translated.
  ///
  /// In en, this message translates to:
  /// **'{amount} GB'**
  String appDataGigabytes(String amount);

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

  /// Home clock: shown in place of the time for the moment before the first tick, or if the clock fails. Not translated.
  ///
  /// In en, this message translates to:
  /// **'--:--'**
  String get homeClockUnavailable;

  /// Home status row: how many phone notifications are unread, next to a red dot. Hidden at 0.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} new}}'**
  String homeUnreadCount(int count);

  /// Home weather row: outdoor temperature in whole degrees of the unit picked in Settings (°C or °F).
  ///
  /// In en, this message translates to:
  /// **'{degrees}°'**
  String homeTemperatureValue(int degrees);

  /// Home weather row: the weather condition (already translated) and the city name.
  ///
  /// In en, this message translates to:
  /// **'{condition} · {city}'**
  String homeWeatherSummary(String condition, String city);

  /// Home weather row: abbreviation shown before the air quality index number. Not translated.
  ///
  /// In en, this message translates to:
  /// **'AQI'**
  String get homeAqiLabel;

  /// Home weather row: shown in place of the city name when the weather is for the phone's own position.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get homeWeatherCurrentLocation;

  /// Home weather row when the weather could not be refreshed: the condition (already translated) and when it was last fetched (already formatted).
  ///
  /// In en, this message translates to:
  /// **'{condition} · updated {time}'**
  String homeWeatherStaleSummary(String condition, String time);

  /// Home weather row before the first weather arrives.
  ///
  /// In en, this message translates to:
  /// **'Getting the weather…'**
  String get homeWeatherLoading;

  /// Home weather row: shown in place of the temperature while there is none.
  ///
  /// In en, this message translates to:
  /// **'--°'**
  String get homeTemperaturePlaceholder;

  /// Home weather row when the location permission is missing; tapping the row opens the steps to grant it.
  ///
  /// In en, this message translates to:
  /// **'Allow location for weather'**
  String get homeWeatherPermissionError;

  /// Home weather row when location is switched off in the phone settings.
  ///
  /// In en, this message translates to:
  /// **'Location is off'**
  String get homeWeatherLocationOffError;

  /// Home weather row when the phone cannot get a location fix.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find your location'**
  String get homeWeatherLocationUnavailableError;

  /// Home weather row when the phone is offline and no earlier weather is stored for this place.
  ///
  /// In en, this message translates to:
  /// **'Offline, no weather yet'**
  String get homeWeatherOfflineError;

  /// Home weather row when the weather service fails and no earlier weather is stored.
  ///
  /// In en, this message translates to:
  /// **'Weather unavailable'**
  String get homeWeatherUnavailableError;

  /// Home battery row: phone battery level.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String homeBatteryPercentValue(int percent);

  /// Home battery row: whether the phone charges, with the battery temperature. status is charging, full, notCharging (plugged in but held, e.g. by an 80% limit) or anything else for on battery.
  ///
  /// In en, this message translates to:
  /// **'{status, select, charging{Charging} full{Full} notCharging{Not charging} other{On battery}} · {temperature}°C'**
  String homeBatteryCaption(String status, int temperature);

  /// Home battery row when the battery reports no temperature: the same status as homeBatteryCaption, without it.
  ///
  /// In en, this message translates to:
  /// **'{status, select, charging{Charging} full{Full} notCharging{Not charging} other{On battery}}'**
  String homeBatteryStatus(String status);

  /// Home battery row: shown in place of the battery level while there is none.
  ///
  /// In en, this message translates to:
  /// **'--%'**
  String get homeBatteryPercentPlaceholder;

  /// Home battery row before the first battery reading arrives.
  ///
  /// In en, this message translates to:
  /// **'Reading the battery…'**
  String get homeBatteryLoading;

  /// Home battery row when the battery cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Battery unavailable'**
  String get homeBatteryUnavailableError;

  /// Home battery row on a device without a battery (a TV box, some tablets on power).
  ///
  /// In en, this message translates to:
  /// **'No battery'**
  String get homeBatteryMissing;

  /// Home battery row while charging: the estimated time the battery is full, already formatted (09:41).
  ///
  /// In en, this message translates to:
  /// **'Full ~{time}'**
  String homeBatteryFullAt(String time);

  /// Label of the Home tile showing how much of the Claude 5-hour usage window is used.
  ///
  /// In en, this message translates to:
  /// **'Claude · 5h window'**
  String get homeClaudeTileLabel;

  /// Small tag on the Claude tile: the usage is an estimate, not an official number.
  ///
  /// In en, this message translates to:
  /// **'est.'**
  String get homeClaudeEstimateLabel;

  /// Claude tile: time left until the usage window resets, already formatted (1h 52m).
  ///
  /// In en, this message translates to:
  /// **'Resets in {duration}'**
  String homeClaudeResetsIn(String duration);

  /// Unit after a percentage value on a Home tile. Not translated.
  ///
  /// In en, this message translates to:
  /// **'%'**
  String get homePercentUnit;

  /// Computer tile: how long ago the last data arrived from the computer.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s ago'**
  String homeComputerSeenAgo(int seconds);

  /// Unit after the computer's processor load on its Home tile. Not translated.
  ///
  /// In en, this message translates to:
  /// **'% cpu'**
  String get homeComputerCpuUnit;

  /// Computer tile: memory used of total, and how long the computer has been running. Numbers and the duration are already formatted.
  ///
  /// In en, this message translates to:
  /// **'RAM {used} / {total} GB · up {uptime}'**
  String homeComputerCaption(String used, String total, String uptime);

  /// Label of the Home tile tracking how much water was drunk today.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get homeWaterTileLabel;

  /// Water tile: glasses drunk today of the daily goal.
  ///
  /// In en, this message translates to:
  /// **'{count} / {goal}'**
  String homeWaterGlasses(int count, int goal);

  /// Water tile: the daily goal in litres after the amount drunk; the number is already formatted.
  ///
  /// In en, this message translates to:
  /// **'/ {goal} L'**
  String homeWaterGoalUnit(String goal);

  /// Water tile: litres still to drink to reach today's goal; the number is already formatted.
  ///
  /// In en, this message translates to:
  /// **'{amount} L left'**
  String homeWaterRemaining(String amount);

  /// Water tile: shown instead of the litres left once today's goal is reached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get homeWaterGoalReached;

  /// Water tile: shown instead of the amount while it is not known. Not translated.
  ///
  /// In en, this message translates to:
  /// **'--'**
  String get homeWaterPlaceholder;

  /// Water tile: shown until today's amount has been read.
  ///
  /// In en, this message translates to:
  /// **'Reading today\'s water…'**
  String get homeWaterLoading;

  /// Water tile: today's amount could not be read; the app tries again by itself.
  ///
  /// In en, this message translates to:
  /// **'Water unavailable'**
  String get homeWaterUnavailableError;

  /// Label of the Home tile showing the phone's network speed and the mobile data used.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get homeNetworkTileLabel;

  /// Unit after the download speed on the network tile. Not translated.
  ///
  /// In en, this message translates to:
  /// **'Mb/s ↓'**
  String get homeNetworkSpeedUnit;

  /// Network tile: shown instead of the download speed while it is not known. Not translated.
  ///
  /// In en, this message translates to:
  /// **'--'**
  String get homeNetworkSpeedPlaceholder;

  /// Network tile, top right: the upload speed in Mb/s, the unit of the download speed below it; the number is already formatted. Not translated.
  ///
  /// In en, this message translates to:
  /// **'↑ {speed}'**
  String homeNetworkUploadSpeed(String speed);

  /// Network tile: mobile data used today and this month, e.g. Today 350 MB · Month 38 GB; both are already formatted with their unit. The non-breaking spaces let it wrap only after the dot.
  ///
  /// In en, this message translates to:
  /// **'Today {today} · Month {month}'**
  String homeNetworkCaption(String today, String month);

  /// Network tile: shown until the mobile data used has been read.
  ///
  /// In en, this message translates to:
  /// **'Reading data usage…'**
  String get homeNetworkUsageLoading;

  /// Network tile: shown instead of the mobile data used when Android's usage access permission is not granted.
  ///
  /// In en, this message translates to:
  /// **'Needs usage access'**
  String get homeNetworkUsageAccessError;

  /// Network tile: shown instead of the mobile data used when it could not be read; the app tries again by itself.
  ///
  /// In en, this message translates to:
  /// **'Data usage unavailable'**
  String get homeNetworkUsageUnavailableError;

  /// Home quick action button that turns the phone's Wi-Fi hotspot on or off.
  ///
  /// In en, this message translates to:
  /// **'Hotspot'**
  String get homeHotspotAction;

  /// Home quick action button that opens the list of apps on the phone.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get homeAppsAction;

  /// Home quick action button that opens Settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeSettingsAction;

  /// Apps screen: button that goes back to the Home page of GH Deck.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get appsBackAction;

  /// Title of the screen that lists every app on the phone.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get appsTitle;

  /// Apps screen: how many apps are listed, under the title.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 app} other{{count} apps}}'**
  String appsCount(int count);

  /// Apps screen: shown for the moment before the list is read.
  ///
  /// In en, this message translates to:
  /// **'Reading your apps…'**
  String get appsLoading;

  /// Apps screen: shown when the phone has no app to list besides GH Deck.
  ///
  /// In en, this message translates to:
  /// **'No other apps on this phone.'**
  String get appsEmptyBody;

  /// Apps screen: shown above the Try again button when the list cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read the apps on this phone.'**
  String get appsLoadError;

  /// Apps screen: button that reads the list again after it failed.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get appsRetryAction;

  /// Apps screen: message shown briefly when the tapped app did not open.
  ///
  /// In en, this message translates to:
  /// **'Can\'t open {app}. It may have been removed.'**
  String appsOpenError(String app);

  /// Screen-reader label of the dots at the bottom of the lock screen that show which swipeable page is open.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String shellPageIndicatorLabel(int current, int total);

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

  /// Label in Settings › Display above the options that keep GH Deck on screen, such as what the Home button opens.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get settingsAlwaysOnLabel;

  /// Settings › Display: row for what the phone's Home button opens; a tap opens the Android page for choosing it. Shares a line with one of the two values below.
  ///
  /// In en, this message translates to:
  /// **'Home button'**
  String get settingsHomeButtonLabel;

  /// Value of the Home button row while GH Deck is the phone's launcher.
  ///
  /// In en, this message translates to:
  /// **'Opens GH Deck'**
  String get settingsHomeButtonOwnLabel;

  /// Value of the Home button row while another app is the phone's launcher, or none is chosen.
  ///
  /// In en, this message translates to:
  /// **'Opens another app'**
  String get settingsHomeButtonOtherLabel;

  /// Brief message when the Android page for choosing the launcher does not open.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the phone\'s settings. Please try again.'**
  String get settingsHomeButtonOpenError;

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

  /// Settings side menu item that opens the weather settings.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get settingsWeatherNavLabel;

  /// Title of the weather settings section.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get settingsWeatherTitle;

  /// Label above the place the weather is for.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get settingsWeatherLocationLabel;

  /// Weather settings: the place shown when the weather follows the phone's position. Tapping it opens the city search.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get settingsWeatherCurrentLocation;

  /// Label above the temperature unit choice.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get settingsWeatherUnitLabel;

  /// Temperature unit option: degrees Celsius.
  ///
  /// In en, this message translates to:
  /// **'°C'**
  String get settingsWeatherCelsiusLabel;

  /// Temperature unit option: degrees Fahrenheit.
  ///
  /// In en, this message translates to:
  /// **'°F'**
  String get settingsWeatherFahrenheitLabel;

  /// Label above the choice of how often the weather is fetched again; the options are durations like 15m, 30m, 1h.
  ///
  /// In en, this message translates to:
  /// **'Refresh every'**
  String get settingsWeatherRefreshLabel;

  /// Shown in the weather settings when the stored choices cannot be read; the defaults are shown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the weather settings.'**
  String get settingsWeatherLoadError;

  /// Brief message when a weather setting cannot be saved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the weather settings. Please try again.'**
  String get settingsWeatherSaveError;

  /// Shown under a feature that cannot run until a permission is granted; permission is that permission's name.
  ///
  /// In en, this message translates to:
  /// **'Needs {permission}'**
  String settingsModuleNeedsPermissionLabel(String permission);

  /// Button on a feature row that opens the steps to grant the permission it needs.
  ///
  /// In en, this message translates to:
  /// **'Grant access'**
  String get settingsModuleGrantAction;

  /// Name of Android's Notification access permission, as the system Settings screen calls it.
  ///
  /// In en, this message translates to:
  /// **'Notification access'**
  String get permissionNotificationAccessLabel;

  /// Heading of the steps to grant Notification access.
  ///
  /// In en, this message translates to:
  /// **'Let GH Deck read notifications'**
  String get permissionNotificationAccessTitle;

  /// Why GH Deck needs Notification access and how it is granted.
  ///
  /// In en, this message translates to:
  /// **'Android only grants this in system Settings, not with a pop-up. Banking and OTP apps stay hidden and are never sent to your computer.'**
  String get permissionNotificationAccessBody;

  /// Name of the location permission.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get permissionLocationLabel;

  /// Heading of the steps to grant the location permission.
  ///
  /// In en, this message translates to:
  /// **'Let GH Deck use your location'**
  String get permissionLocationTitle;

  /// Why GH Deck needs the location permission.
  ///
  /// In en, this message translates to:
  /// **'Only used to show the weather where you are. You can type a city instead.'**
  String get permissionLocationBody;

  /// Name of Android's Nearby devices permission (Bluetooth scan and connect), as the system pop-up calls it.
  ///
  /// In en, this message translates to:
  /// **'Nearby devices'**
  String get permissionBluetoothLabel;

  /// Heading of the steps to grant the Nearby devices (Bluetooth) permission.
  ///
  /// In en, this message translates to:
  /// **'Let GH Deck find your computer'**
  String get permissionBluetoothTitle;

  /// Why GH Deck needs the Nearby devices (Bluetooth) permission.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth links the deck to your computer. Android lists it as Nearby devices.'**
  String get permissionBluetoothBody;

  /// Name of the permission to show notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionPostNotificationsLabel;

  /// Heading of the steps to grant the permission to show notifications.
  ///
  /// In en, this message translates to:
  /// **'Let GH Deck send reminders'**
  String get permissionPostNotificationsTitle;

  /// Why GH Deck needs the permission to show notifications.
  ///
  /// In en, this message translates to:
  /// **'Reminders show as notifications when the screen is off or another app is open.'**
  String get permissionPostNotificationsBody;

  /// Name of the app's accessibility service, exactly as Android lists it in Settings › Accessibility (hotspot_accessibility_label in strings.xml).
  ///
  /// In en, this message translates to:
  /// **'GH Deck hotspot switch'**
  String get permissionHotspotControlLabel;

  /// Heading of the steps to switch on the accessibility service that taps the hotspot switch.
  ///
  /// In en, this message translates to:
  /// **'Let GH Deck switch the hotspot'**
  String get permissionHotspotControlTitle;

  /// Why GH Deck needs its accessibility service.
  ///
  /// In en, this message translates to:
  /// **'Android lets no app switch the hotspot directly, so GH Deck opens its page in Settings, taps the switch and comes back. It is used for nothing else.'**
  String get permissionHotspotControlBody;

  /// Top-left button on the permission steps screen; goes back without granting.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get permissionGuideBackAction;

  /// Note on the permission steps screen while the permission is not granted.
  ///
  /// In en, this message translates to:
  /// **'Not granted yet, so this stays off.'**
  String get permissionGuideNotGrantedNote;

  /// Note on the permission steps screen when the phone or platform has no such permission.
  ///
  /// In en, this message translates to:
  /// **'This device can\'t grant it, so this stays off.'**
  String get permissionGuideUnavailableNote;

  /// Step title: Android 13+ blocks some permissions for apps installed outside Play until the user allows restricted settings.
  ///
  /// In en, this message translates to:
  /// **'Allow restricted settings'**
  String get permissionGuideRestrictedTitle;

  /// How to allow restricted settings; menu names as Android shows them.
  ///
  /// In en, this message translates to:
  /// **'Android 13+ for apps installed outside Play. App info → ⋮ → Allow restricted settings.'**
  String get permissionGuideRestrictedBody;

  /// Step title; permission is the permission's name.
  ///
  /// In en, this message translates to:
  /// **'Turn on {permission}'**
  String permissionGuideTurnOnTitle(String permission);

  /// Step text when the permission can only be granted in system Settings.
  ///
  /// In en, this message translates to:
  /// **'Find GH Deck in the list and switch it on.'**
  String get permissionGuideTurnOnSettingsBody;

  /// Step text when Android can ask with its pop-up.
  ///
  /// In en, this message translates to:
  /// **'Tap Allow in the pop-up.'**
  String get permissionGuideTurnOnPopupBody;

  /// Button that opens the system Settings screen for the permission.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get permissionGuideOpenSettingsAction;

  /// Button that shows Android's permission pop-up.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get permissionGuideAllowAction;

  /// Last step title on the permission steps screen.
  ///
  /// In en, this message translates to:
  /// **'Come back here'**
  String get permissionGuideComeBackTitle;

  /// Last step text: the app checks the permission again when the user returns.
  ///
  /// In en, this message translates to:
  /// **'Return to GH Deck and it checks again.'**
  String get permissionGuideComeBackBody;

  /// Button that leaves the permission steps screen without granting.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get permissionGuideNotNowAction;

  /// Button that checks the permission again.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get permissionGuideCheckAgainAction;

  /// Shown on the permission steps screen when the permission cannot be checked.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check the permission. Please try again.'**
  String get permissionGuideLoadError;

  /// Brief message when the system pop-up or Settings screen cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the system screen. Please try again.'**
  String get permissionGuideActionError;

  /// Weather condition: some clouds, some sun.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get weatherConditionPartlyCloudy;

  /// Weather condition: no clouds (WMO code 0).
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get weatherConditionClear;

  /// Weather condition: a few clouds (WMO code 1).
  ///
  /// In en, this message translates to:
  /// **'Mostly clear'**
  String get weatherConditionMainlyClear;

  /// Weather condition: the sky is covered by clouds (WMO code 3).
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get weatherConditionOvercast;

  /// Weather condition: fog or rime fog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get weatherConditionFog;

  /// Weather condition: light, fine rain of any intensity.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get weatherConditionDrizzle;

  /// Weather condition: rain of any intensity.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get weatherConditionRain;

  /// Weather condition: freezing drizzle or freezing rain.
  ///
  /// In en, this message translates to:
  /// **'Freezing rain'**
  String get weatherConditionFreezingRain;

  /// Weather condition: rain showers of any intensity.
  ///
  /// In en, this message translates to:
  /// **'Showers'**
  String get weatherConditionRainShowers;

  /// Weather condition: snowfall or snow grains.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get weatherConditionSnow;

  /// Weather condition: snow showers.
  ///
  /// In en, this message translates to:
  /// **'Snow showers'**
  String get weatherConditionSnowShowers;

  /// Weather condition: thunderstorm, with or without hail.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get weatherConditionThunderstorm;

  /// Weather condition: the weather service sent a code the app does not know.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get weatherConditionUnknown;

  /// City search: the search field's hint and screen reader label.
  ///
  /// In en, this message translates to:
  /// **'Search city'**
  String get citySearchFieldLabel;

  /// City search: screen reader label of the back button.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get citySearchBackAction;

  /// City search: screen reader label of the button that clears the field.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get citySearchClearAction;

  /// City search: the first chip, which makes the weather follow the phone's position again.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get citySearchUseDeviceLocationAction;

  /// City search: line under the results. Open-Meteo is a brand name, not translated.
  ///
  /// In en, this message translates to:
  /// **'Results from Open-Meteo · tap one to choose'**
  String get citySearchSourceHint;

  /// City search: line shown before enough has been typed to search.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 letters'**
  String get citySearchTypeHint;

  /// City search: shown when nothing matches what was typed.
  ///
  /// In en, this message translates to:
  /// **'No matching places'**
  String get citySearchNoResults;

  /// City search: shown when the search fails because the phone is offline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect. Check the internet connection.'**
  String get citySearchOfflineError;

  /// City search: shown when the search service fails.
  ///
  /// In en, this message translates to:
  /// **'City search isn\'t responding. Try again later.'**
  String get citySearchUnavailableError;

  /// City search: brief message when the picked place cannot be saved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the place. Please try again.'**
  String get citySearchSaveError;

  /// Name of the Android notification channel for warnings such as a hot battery; shown in the phone's notification settings.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get notificationAlertsChannelName;

  /// Description of the Alerts notification channel, shown under its name in the phone's notification settings.
  ///
  /// In en, this message translates to:
  /// **'Warnings from GH Deck, such as a hot or fully charged battery.'**
  String get notificationAlertsChannelDescription;

  /// Name of the Battery alerts module in Settings › Modules: notifications when the battery is hot or charged.
  ///
  /// In en, this message translates to:
  /// **'Battery alerts'**
  String get batteryAlertsModuleTitle;

  /// Notification title when the phone battery reaches the hot threshold the user picked.
  ///
  /// In en, this message translates to:
  /// **'Battery is hot'**
  String get batteryHotAlertTitle;

  /// Notification body for a hot battery, with its temperature.
  ///
  /// In en, this message translates to:
  /// **'{temperature}°C. Unplug the charger or move the phone somewhere cooler.'**
  String batteryHotAlertBody(int temperature);

  /// Notification body when Android reports the battery overheating but gives no temperature.
  ///
  /// In en, this message translates to:
  /// **'Android reports the battery is overheating. Unplug the charger or move the phone somewhere cooler.'**
  String get batteryOverheatAlertBody;

  /// Notification title when a plugged-in battery reaches the charge level the user picked.
  ///
  /// In en, this message translates to:
  /// **'Battery at {percent}%'**
  String batteryChargedAlertTitle(int percent);

  /// Notification body when the battery reached the charge level the user picked.
  ///
  /// In en, this message translates to:
  /// **'You can unplug the charger.'**
  String get batteryChargedAlertBody;

  /// Settings side menu item that opens the battery alert settings.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get settingsBatteryNavLabel;

  /// Title of Settings › Battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get settingsBatteryTitle;

  /// Settings › Battery: shown while the Battery alerts module is off or missing the notification permission.
  ///
  /// In en, this message translates to:
  /// **'Battery alerts aren\'t running. Turn them on in Modules and allow notifications.'**
  String get settingsBatteryModuleOffHint;

  /// Settings › Battery: switch for the hot battery alert.
  ///
  /// In en, this message translates to:
  /// **'Hot battery'**
  String get settingsBatteryHotLabel;

  /// Settings › Battery: label above the temperature choices for the hot battery alert.
  ///
  /// In en, this message translates to:
  /// **'Alert from'**
  String get settingsBatteryHotThresholdLabel;

  /// Settings › Battery: switch for the alert when a plugged-in battery reaches a level.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get settingsBatteryChargedLabel;

  /// Settings › Battery: label above the battery level choices for the charged alert.
  ///
  /// In en, this message translates to:
  /// **'Alert at'**
  String get settingsBatteryChargeLimitLabel;

  /// Settings › Battery: one temperature choice.
  ///
  /// In en, this message translates to:
  /// **'{celsius}°C'**
  String settingsBatteryCelsiusOption(int celsius);

  /// Settings › Battery: one battery level choice.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String settingsBatteryPercentOption(int percent);

  /// Settings › Battery when the stored choices cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the battery settings.'**
  String get settingsBatteryLoadError;

  /// Settings › Battery: brief message when a change cannot be saved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the battery settings. Please try again.'**
  String get settingsBatterySaveError;

  /// Android channel name for the foreground service.
  ///
  /// In en, this message translates to:
  /// **'Background service'**
  String get foregroundNotificationChannelName;

  /// Text of the foreground service notification.
  ///
  /// In en, this message translates to:
  /// **'GH Deck is running in the background'**
  String get foregroundNotificationBody;

  /// Action that stops the foreground service.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get foregroundNotificationStopAction;

  /// Keep-alive setup. Keep GH Deck running
  ///
  /// In en, this message translates to:
  /// **'Keep GH Deck running'**
  String get keepAliveTitle;

  /// Keep-alive setup. Set up background access so GH Deck can keep working when the screen is off. Tick the ColorOS steps after you change them.
  ///
  /// In en, this message translates to:
  /// **'Set up background access so GH Deck can keep working when the screen is off. Tick the ColorOS steps after you change them.'**
  String get keepAliveBody;

  /// Keep-alive setup. Battery optimization
  ///
  /// In en, this message translates to:
  /// **'Battery optimization'**
  String get keepAliveBatteryTitle;

  /// Keep-alive setup. Find GH Deck in battery optimization settings and choose Don’t optimize.
  ///
  /// In en, this message translates to:
  /// **'Find GH Deck in battery optimization settings and choose Don’t optimize.'**
  String get keepAliveBatteryBody;

  /// Keep-alive setup. Battery optimization is off for GH Deck.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization is off for GH Deck.'**
  String get keepAliveBatteryEnabled;

  /// Keep-alive setup. Auto launch
  ///
  /// In en, this message translates to:
  /// **'Auto launch'**
  String get keepAliveAutoStartTitle;

  /// Keep-alive setup. Allow GH Deck to start automatically in ColorOS settings.
  ///
  /// In en, this message translates to:
  /// **'Allow GH Deck to start automatically in ColorOS settings.'**
  String get keepAliveAutoStartBody;

  /// Keep-alive setup. In ColorOS Settings, search for Auto launch and enable GH Deck. Menu names can vary by version.
  ///
  /// In en, this message translates to:
  /// **'In ColorOS Settings, search for Auto launch and enable GH Deck. Menu names can vary by version.'**
  String get keepAliveAutoStartFallback;

  /// Keep-alive setup. Background activity
  ///
  /// In en, this message translates to:
  /// **'Background activity'**
  String get keepAliveBackgroundTitle;

  /// Keep-alive setup. Open GH Deck’s App info, then Battery usage, and allow background activity.
  ///
  /// In en, this message translates to:
  /// **'Open GH Deck’s App info, then Battery usage, and allow background activity.'**
  String get keepAliveBackgroundBody;

  /// Keep-alive setup. Lock in Recents
  ///
  /// In en, this message translates to:
  /// **'Lock in Recents'**
  String get keepAliveRecentsTitle;

  /// Keep-alive setup. Open Recents, then use the menu on the GH Deck card to lock it.
  ///
  /// In en, this message translates to:
  /// **'Open Recents, then use the menu on the GH Deck card to lock it.'**
  String get keepAliveRecentsBody;

  /// Keep-alive setup. Open battery settings
  ///
  /// In en, this message translates to:
  /// **'Open battery settings'**
  String get keepAliveOpenSettingsAction;

  /// Keep-alive setup. Open auto launch settings
  ///
  /// In en, this message translates to:
  /// **'Open auto launch settings'**
  String get keepAliveOpenAutoStartAction;

  /// Keep-alive setup. Done
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get keepAliveDoneAction;

  /// Keep-alive setup. Do this later
  ///
  /// In en, this message translates to:
  /// **'Do this later'**
  String get keepAliveLaterAction;

  /// Keep-alive setup. Retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get keepAliveRetryAction;

  /// Keep-alive setup. Could not access device settings. Try again.
  ///
  /// In en, this message translates to:
  /// **'Could not access device settings. Try again.'**
  String get keepAliveError;

  /// Heading of the card that opens from the Home water tile to log a glass.
  ///
  /// In en, this message translates to:
  /// **'Water today'**
  String get waterCardTitle;

  /// Water card: litres drunk of the daily goal (already formatted), then the same in glasses.
  ///
  /// In en, this message translates to:
  /// **'{glassGoal, plural, =1{{amount} of {goal} L · {count} of 1 glass} other{{amount} of {goal} L · {count} of {glassGoal} glasses}}'**
  String waterCardSummary(int glassGoal, String amount, String goal, int count);

  /// Water card: share of the daily goal drunk, inside the progress ring.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String waterCardPercentValue(int percent);

  /// Water card button that logs a glass of this size.
  ///
  /// In en, this message translates to:
  /// **'+{ml} ml'**
  String waterCardAddAction(int ml);

  /// Water card button that takes back today's latest glass of this size.
  ///
  /// In en, this message translates to:
  /// **'Undo {ml} ml'**
  String waterCardUndoAction(int ml);

  /// Water card: the undo button, disabled, while nothing is logged today.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get waterCardUndoEmptyAction;

  /// Water card button that closes the card.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get waterCardCloseAction;

  /// Water card: today's amount could not be read; the app tries again every minute.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read today\'s water. Trying again soon.'**
  String get waterCardUnavailableError;

  /// Water card: logging or undoing a glass failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the change. Please try again.'**
  String get waterCardSaveError;

  /// Heading of the card shown when the water reminder fires.
  ///
  /// In en, this message translates to:
  /// **'Time for water'**
  String get reminderCardWaterTitle;

  /// Water reminder card: litres drunk of the daily goal, both already formatted, while no glass is logged today.
  ///
  /// In en, this message translates to:
  /// **'{amount} of {goal} L today'**
  String reminderCardWaterSummary(String amount, String goal);

  /// Water reminder card: litres drunk of the daily goal, then how long ago the last glass was; all already formatted.
  ///
  /// In en, this message translates to:
  /// **'{amount} of {goal} L today · last glass {duration} ago'**
  String reminderCardWaterLastGlassSummary(String amount, String goal, String duration);

  /// Water reminder card button that logs a glass of this size and closes the card.
  ///
  /// In en, this message translates to:
  /// **'+{ml} ml'**
  String reminderCardWaterAddAction(int ml);

  /// Heading of the card shown when the eye break reminder fires.
  ///
  /// In en, this message translates to:
  /// **'Rest your eyes'**
  String get reminderCardEyeBreakTitle;

  /// Eye break reminder card: what to do (the 20-20-20 rule).
  ///
  /// In en, this message translates to:
  /// **'Look at something 6 m away for 20 seconds.'**
  String get reminderCardEyeBreakBody;

  /// Heading of the card shown when the stand-up reminder fires.
  ///
  /// In en, this message translates to:
  /// **'Time to stand up'**
  String get reminderCardStandUpTitle;

  /// Stand-up reminder card: what to do.
  ///
  /// In en, this message translates to:
  /// **'Stretch or walk around for a few minutes.'**
  String get reminderCardStandUpBody;

  /// Heading of the card shown when the bedtime reminder fires.
  ///
  /// In en, this message translates to:
  /// **'Time for bed'**
  String get reminderCardBedtimeTitle;

  /// Bedtime reminder card: what to do.
  ///
  /// In en, this message translates to:
  /// **'Put the screens away and get some rest.'**
  String get reminderCardBedtimeBody;

  /// Reminder card button that logs the reminder as done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reminderCardDoneAction;

  /// Reminder card button that shows the reminder again after this many minutes.
  ///
  /// In en, this message translates to:
  /// **'Snooze {minutes} min'**
  String reminderCardSnoozeAction(int minutes);

  /// Reminder card button that closes the reminder without doing it.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get reminderCardSkipAction;

  /// Reminder card, under the buttons: it closes itself after this many minutes.
  ///
  /// In en, this message translates to:
  /// **'Auto-dismisses after {minutes} min · logged as missed'**
  String reminderCardAutoDismissHint(int minutes);

  /// Reminder card: saving the answer, snooze or glass failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your answer. Please try again.'**
  String get reminderCardSaveError;

  /// Name of the water reminder in Settings › Reminders.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get reminderWaterLabel;

  /// Name of the eye break reminder in Settings › Reminders: every 20 minutes, look 20 feet away for 20 seconds.
  ///
  /// In en, this message translates to:
  /// **'Eye break 20-20-20'**
  String get reminderEyeBreakLabel;

  /// Name of the stand-up reminder in Settings › Reminders.
  ///
  /// In en, this message translates to:
  /// **'Stand up'**
  String get reminderStandUpLabel;

  /// Name of the bedtime reminder in Settings › Reminders.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get reminderBedtimeLabel;

  /// Settings side menu item that opens the reminder settings.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsRemindersNavLabel;

  /// Title of Settings › Reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsRemindersTitle;

  /// Settings › Reminders: under a reminder's name, how often it comes.
  ///
  /// In en, this message translates to:
  /// **'Every {minutes} min'**
  String settingsRemindersIntervalSummary(int minutes);

  /// Settings › Reminders: under a reminder's name, the time of day it comes; already formatted.
  ///
  /// In en, this message translates to:
  /// **'Daily {time}'**
  String settingsRemindersDailySummary(String time);

  /// Settings › Reminders: under the name of a reminder that is switched off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsRemindersOffSummary;

  /// Settings › Reminders: row that sets how often a reminder comes.
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get settingsRemindersIntervalLabel;

  /// Settings › Reminders: a choice of how many minutes apart a reminder comes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String settingsRemindersIntervalOption(int minutes);

  /// Settings › Reminders: row that sets the time of day of a daily reminder.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get settingsRemindersDailyTimeLabel;

  /// Settings › Reminders: switch and times of day between which a reminder may come.
  ///
  /// In en, this message translates to:
  /// **'Active hours'**
  String get settingsRemindersActiveHoursLabel;

  /// Settings › Reminders: shown instead of the times while active hours are off.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get settingsRemindersAllDayLabel;

  /// Settings › Reminders: read by screen readers for the start of the active hours.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get settingsRemindersFromLabel;

  /// Settings › Reminders: read by screen readers for the end of the active hours.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get settingsRemindersToLabel;

  /// Settings › Reminders: the reminders could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the reminders.'**
  String get settingsRemindersLoadError;

  /// Brief message when a reminder setting cannot be saved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the reminder. Please try again.'**
  String get settingsRemindersSaveError;

  /// Settings › Reminders, water: row that sets how much to drink a day.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get settingsRemindersGoalLabel;

  /// Settings › Reminders, water: the daily goal in litres; the number is already formatted.
  ///
  /// In en, this message translates to:
  /// **'{amount} L'**
  String settingsRemindersGoalValue(String amount);

  /// Settings › Reminders, water: shown instead of the goal while it is not known. Not translated.
  ///
  /// In en, this message translates to:
  /// **'--'**
  String get settingsRemindersGoalPlaceholder;

  /// Settings › Reminders, water: read by screen readers for the minus button of the daily goal.
  ///
  /// In en, this message translates to:
  /// **'Decrease goal'**
  String get settingsRemindersGoalDecreaseAction;

  /// Settings › Reminders, water: read by screen readers for the plus button of the daily goal.
  ///
  /// In en, this message translates to:
  /// **'Increase goal'**
  String get settingsRemindersGoalIncreaseAction;

  /// Settings › Reminders, water: row that sets the size of the glass the user drinks from.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get settingsRemindersGlassLabel;

  /// Settings › Reminders, water: a choice of glass size.
  ///
  /// In en, this message translates to:
  /// **'{ml} ml'**
  String settingsRemindersGlassOption(int ml);

  /// Brief message when the daily goal or glass size cannot be saved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the water settings. Please try again.'**
  String get settingsRemindersWaterSaveError;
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
