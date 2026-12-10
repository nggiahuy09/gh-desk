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
  String appDurationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String appDurationHours(int hours) {
    return '${hours}h';
  }

  @override
  String appDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String appDurationDays(int days) {
    return '${days}d';
  }

  @override
  String appDurationDaysHours(int days, int hours) {
    return '${days}d ${hours}h';
  }

  @override
  String get homeSettingsAction => 'Settings';

  @override
  String shellPageIndicatorLabel(int current, int total) {
    return 'Page $current of $total';
  }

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

  @override
  String get settingsDisplayNavLabel => 'Display';

  @override
  String get settingsDisplayTitle => 'Display';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get settingsLanguageSystemLabel => 'System';

  @override
  String get settingsLanguageEnglishLabel => 'EN';

  @override
  String get settingsLanguageVietnameseLabel => 'VI';

  @override
  String get settingsLanguageSaveError => 'Couldn\'t change the language. Please try again.';

  @override
  String settingsModuleNeedsPermissionLabel(String permission) {
    return 'Needs $permission';
  }

  @override
  String get settingsModuleGrantAction => 'Grant access';

  @override
  String get permissionNotificationAccessLabel => 'Notification access';

  @override
  String get permissionNotificationAccessTitle => 'Let GH Deck read notifications';

  @override
  String get permissionNotificationAccessBody =>
      'Android only grants this in system Settings, not with a pop-up. Banking and OTP apps stay hidden and are never sent to your computer.';

  @override
  String get permissionLocationLabel => 'Location';

  @override
  String get permissionLocationTitle => 'Let GH Deck use your location';

  @override
  String get permissionLocationBody => 'Only used to show the weather where you are. You can type a city instead.';

  @override
  String get permissionBluetoothLabel => 'Nearby devices';

  @override
  String get permissionBluetoothTitle => 'Let GH Deck find your computer';

  @override
  String get permissionBluetoothBody => 'Bluetooth links the deck to your computer. Android lists it as Nearby devices.';

  @override
  String get permissionPostNotificationsLabel => 'Notifications';

  @override
  String get permissionPostNotificationsTitle => 'Let GH Deck send reminders';

  @override
  String get permissionPostNotificationsBody => 'Reminders show as notifications when the screen is off or another app is open.';

  @override
  String get permissionGuideBackAction => 'Back';

  @override
  String get permissionGuideNotGrantedNote => 'Not granted yet, so this stays off.';

  @override
  String get permissionGuideUnavailableNote => 'This device can\'t grant it, so this stays off.';

  @override
  String get permissionGuideRestrictedTitle => 'Allow restricted settings';

  @override
  String get permissionGuideRestrictedBody => 'Android 13+ for apps installed outside Play. App info → ⋮ → Allow restricted settings.';

  @override
  String permissionGuideTurnOnTitle(String permission) {
    return 'Turn on $permission';
  }

  @override
  String get permissionGuideTurnOnSettingsBody => 'Find GH Deck in the list and switch it on.';

  @override
  String get permissionGuideTurnOnPopupBody => 'Tap Allow in the pop-up.';

  @override
  String get permissionGuideOpenSettingsAction => 'Open settings';

  @override
  String get permissionGuideAllowAction => 'Allow';

  @override
  String get permissionGuideComeBackTitle => 'Come back here';

  @override
  String get permissionGuideComeBackBody => 'Return to GH Deck and it checks again.';

  @override
  String get permissionGuideNotNowAction => 'Not now';

  @override
  String get permissionGuideCheckAgainAction => 'Check again';

  @override
  String get permissionGuideLoadError => 'Couldn\'t check the permission. Please try again.';

  @override
  String get permissionGuideActionError => 'Couldn\'t open the system screen. Please try again.';
}
