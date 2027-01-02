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
  String get appUnknownError => 'Something went wrong. Please try again.';

  @override
  String get appNetworkError => 'Couldn\'t connect. Check the internet connection and try again.';

  @override
  String get appServerError => 'The service isn\'t responding right now. Please try again later.';

  @override
  String get appLocationPermissionError => 'Allow location access, or choose a city in Settings.';

  @override
  String get appLocationServiceError => 'Location is turned off. Turn it on, or choose a city in Settings.';

  @override
  String get appLocationUnavailableError => 'Couldn\'t find where you are. Try again, or choose a city in Settings.';

  @override
  String get appUsageAccessError => 'Allow usage access in the phone settings to see mobile data.';

  @override
  String get appHotspotAccessError => 'Switch on GH Deck in the phone\'s Accessibility settings to use the hotspot button.';

  @override
  String get appHotspotNotChangedError => 'The hotspot didn\'t change. Please try again.';

  @override
  String get appHotspotPhoneLockedError => 'Unlock the phone, then try again.';

  @override
  String get appHotspotSwitchLockedError => 'The phone won\'t let the hotspot be switched right now. If Data Saver is on, turn it off.';

  @override
  String get appHotspotUnavailableError => 'GH Deck can\'t switch the hotspot on this phone.';

  @override
  String appDataMegabytes(String amount) {
    return '$amount MB';
  }

  @override
  String appDataGigabytes(String amount) {
    return '$amount GB';
  }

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
  String get homeClockUnavailable => '--:--';

  @override
  String homeUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new',
    );
    return '$_temp0';
  }

  @override
  String homeTemperatureValue(int degrees) {
    return '$degrees°';
  }

  @override
  String homeWeatherSummary(String condition, String city) {
    return '$condition · $city';
  }

  @override
  String get homeAqiLabel => 'AQI';

  @override
  String get homeWeatherCurrentLocation => 'Current location';

  @override
  String homeWeatherStaleSummary(String condition, String time) {
    return '$condition · updated $time';
  }

  @override
  String get homeWeatherLoading => 'Getting the weather…';

  @override
  String get homeTemperaturePlaceholder => '--°';

  @override
  String get homeWeatherPermissionError => 'Allow location for weather';

  @override
  String get homeWeatherLocationOffError => 'Location is off';

  @override
  String get homeWeatherLocationUnavailableError => 'Can\'t find your location';

  @override
  String get homeWeatherOfflineError => 'Offline, no weather yet';

  @override
  String get homeWeatherUnavailableError => 'Weather unavailable';

  @override
  String homeBatteryPercentValue(int percent) {
    return '$percent%';
  }

  @override
  String homeBatteryCaption(String status, int temperature) {
    String _temp0 = intl.Intl.selectLogic(
      status,
      {
        'charging': 'Charging',
        'full': 'Full',
        'notCharging': 'Not charging',
        'other': 'On battery',
      },
    );
    return '$_temp0 · $temperature°C';
  }

  @override
  String homeBatteryStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(
      status,
      {
        'charging': 'Charging',
        'full': 'Full',
        'notCharging': 'Not charging',
        'other': 'On battery',
      },
    );
    return '$_temp0';
  }

  @override
  String get homeBatteryPercentPlaceholder => '--%';

  @override
  String get homeBatteryLoading => 'Reading the battery…';

  @override
  String get homeBatteryUnavailableError => 'Battery unavailable';

  @override
  String get homeBatteryMissing => 'No battery';

  @override
  String homeBatteryFullAt(String time) {
    return 'Full ~$time';
  }

  @override
  String get homeClaudeTileLabel => 'Claude · 5h window';

  @override
  String get homeClaudeEstimateLabel => 'est.';

  @override
  String homeClaudeResetsIn(String duration) {
    return 'Resets in $duration';
  }

  @override
  String get homePercentUnit => '%';

  @override
  String homeComputerSeenAgo(int seconds) {
    return '${seconds}s ago';
  }

  @override
  String get homeComputerCpuUnit => '% cpu';

  @override
  String homeComputerCaption(String used, String total, String uptime) {
    return 'RAM $used / $total GB · up $uptime';
  }

  @override
  String get homeWaterTileLabel => 'Water';

  @override
  String homeWaterGlasses(int count, int goal) {
    return '$count / $goal';
  }

  @override
  String homeWaterGoalUnit(String goal) {
    return '/ $goal L';
  }

  @override
  String homeWaterRemaining(String amount) {
    return '$amount L left';
  }

  @override
  String get homeWaterGoalReached => 'Goal reached';

  @override
  String get homeWaterPlaceholder => '--';

  @override
  String get homeWaterLoading => 'Reading today\'s water…';

  @override
  String get homeWaterUnavailableError => 'Water unavailable';

  @override
  String get homeNetworkTileLabel => 'Network';

  @override
  String get homeNetworkSpeedUnit => 'Mb/s ↓';

  @override
  String get homeNetworkSpeedPlaceholder => '--';

  @override
  String homeNetworkUploadSpeed(String speed) {
    return '↑ $speed';
  }

  @override
  String homeNetworkCaption(String today, String month) {
    return 'Today $today · Month $month';
  }

  @override
  String get homeNetworkUsageLoading => 'Reading data usage…';

  @override
  String get homeNetworkUsageAccessError => 'Needs usage access';

  @override
  String get homeNetworkUsageUnavailableError => 'Data usage unavailable';

  @override
  String get homeHotspotAction => 'Hotspot';

  @override
  String get homeAppsAction => 'Apps';

  @override
  String get homeSettingsAction => 'Settings';

  @override
  String get appsBackAction => 'Home';

  @override
  String get appsTitle => 'Apps';

  @override
  String appsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps',
      one: '1 app',
    );
    return '$_temp0';
  }

  @override
  String get appsLoading => 'Reading your apps…';

  @override
  String get appsEmptyBody => 'No other apps on this phone.';

  @override
  String get appsLoadError => 'Can\'t read the apps on this phone.';

  @override
  String get appsRetryAction => 'Try again';

  @override
  String appsOpenError(String app) {
    return 'Can\'t open $app. It may have been removed.';
  }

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
  String get settingsAlwaysOnLabel => 'Always on';

  @override
  String get settingsHomeButtonLabel => 'Home button';

  @override
  String get settingsHomeButtonOwnLabel => 'Opens GH Deck';

  @override
  String get settingsHomeButtonOtherLabel => 'Opens another app';

  @override
  String get settingsHomeButtonOpenError => 'Couldn\'t open the phone\'s settings. Please try again.';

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
  String get settingsWeatherNavLabel => 'Weather';

  @override
  String get settingsWeatherTitle => 'Weather';

  @override
  String get settingsWeatherLocationLabel => 'Location';

  @override
  String get settingsWeatherCurrentLocation => 'Current location';

  @override
  String get settingsWeatherUnitLabel => 'Unit';

  @override
  String get settingsWeatherCelsiusLabel => '°C';

  @override
  String get settingsWeatherFahrenheitLabel => '°F';

  @override
  String get settingsWeatherRefreshLabel => 'Refresh every';

  @override
  String get settingsWeatherLoadError => 'Couldn\'t read the weather settings.';

  @override
  String get settingsWeatherSaveError => 'Couldn\'t save the weather settings. Please try again.';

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
  String get permissionHotspotControlLabel => 'GH Deck hotspot switch';

  @override
  String get permissionHotspotControlTitle => 'Let GH Deck switch the hotspot';

  @override
  String get permissionHotspotControlBody =>
      'Android lets no app switch the hotspot directly, so GH Deck opens its page in Settings, taps the switch and comes back. It is used for nothing else.';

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

  @override
  String get weatherConditionPartlyCloudy => 'Partly cloudy';

  @override
  String get weatherConditionClear => 'Clear';

  @override
  String get weatherConditionMainlyClear => 'Mostly clear';

  @override
  String get weatherConditionOvercast => 'Overcast';

  @override
  String get weatherConditionFog => 'Fog';

  @override
  String get weatherConditionDrizzle => 'Drizzle';

  @override
  String get weatherConditionRain => 'Rain';

  @override
  String get weatherConditionFreezingRain => 'Freezing rain';

  @override
  String get weatherConditionRainShowers => 'Showers';

  @override
  String get weatherConditionSnow => 'Snow';

  @override
  String get weatherConditionSnowShowers => 'Snow showers';

  @override
  String get weatherConditionThunderstorm => 'Thunderstorm';

  @override
  String get weatherConditionUnknown => 'Unknown';

  @override
  String get citySearchFieldLabel => 'Search city';

  @override
  String get citySearchBackAction => 'Back';

  @override
  String get citySearchClearAction => 'Clear';

  @override
  String get citySearchUseDeviceLocationAction => 'Use my location';

  @override
  String get citySearchSourceHint => 'Results from Open-Meteo · tap one to choose';

  @override
  String get citySearchTypeHint => 'Type at least 2 letters';

  @override
  String get citySearchNoResults => 'No matching places';

  @override
  String get citySearchOfflineError => 'Couldn\'t connect. Check the internet connection.';

  @override
  String get citySearchUnavailableError => 'City search isn\'t responding. Try again later.';

  @override
  String get citySearchSaveError => 'Couldn\'t save the place. Please try again.';

  @override
  String get notificationAlertsChannelName => 'Alerts';

  @override
  String get notificationAlertsChannelDescription => 'Warnings from GH Deck, such as a hot or fully charged battery.';

  @override
  String get batteryAlertsModuleTitle => 'Battery alerts';

  @override
  String get batteryHotAlertTitle => 'Battery is hot';

  @override
  String batteryHotAlertBody(int temperature) {
    return '$temperature°C. Unplug the charger or move the phone somewhere cooler.';
  }

  @override
  String get batteryOverheatAlertBody => 'Android reports the battery is overheating. Unplug the charger or move the phone somewhere cooler.';

  @override
  String batteryChargedAlertTitle(int percent) {
    return 'Battery at $percent%';
  }

  @override
  String get batteryChargedAlertBody => 'You can unplug the charger.';

  @override
  String get settingsBatteryNavLabel => 'Battery';

  @override
  String get settingsBatteryTitle => 'Battery';

  @override
  String get settingsBatteryModuleOffHint => 'Battery alerts aren\'t running. Turn them on in Modules and allow notifications.';

  @override
  String get settingsBatteryHotLabel => 'Hot battery';

  @override
  String get settingsBatteryHotThresholdLabel => 'Alert from';

  @override
  String get settingsBatteryChargedLabel => 'Charged';

  @override
  String get settingsBatteryChargeLimitLabel => 'Alert at';

  @override
  String settingsBatteryCelsiusOption(int celsius) {
    return '$celsius°C';
  }

  @override
  String settingsBatteryPercentOption(int percent) {
    return '$percent%';
  }

  @override
  String get settingsBatteryLoadError => 'Couldn\'t read the battery settings.';

  @override
  String get settingsBatterySaveError => 'Couldn\'t save the battery settings. Please try again.';

  @override
  String get foregroundNotificationChannelName => 'Background service';

  @override
  String get foregroundNotificationBody => 'GH Deck is running in the background';

  @override
  String get foregroundNotificationStopAction => 'Stop';

  @override
  String get keepAliveTitle => 'Keep GH Deck running';

  @override
  String get keepAliveBody => 'Set up background access so GH Deck can keep working when the screen is off. Tick the ColorOS steps after you change them.';

  @override
  String get keepAliveBatteryTitle => 'Battery optimization';

  @override
  String get keepAliveBatteryBody => 'Find GH Deck in battery optimization settings and choose Don’t optimize.';

  @override
  String get keepAliveBatteryEnabled => 'Battery optimization is off for GH Deck.';

  @override
  String get keepAliveAutoStartTitle => 'Auto launch';

  @override
  String get keepAliveAutoStartBody => 'Allow GH Deck to start automatically in ColorOS settings.';

  @override
  String get keepAliveAutoStartFallback => 'In ColorOS Settings, search for Auto launch and enable GH Deck. Menu names can vary by version.';

  @override
  String get keepAliveBackgroundTitle => 'Background activity';

  @override
  String get keepAliveBackgroundBody => 'Open GH Deck’s App info, then Battery usage, and allow background activity.';

  @override
  String get keepAliveRecentsTitle => 'Lock in Recents';

  @override
  String get keepAliveRecentsBody => 'Open Recents, then use the menu on the GH Deck card to lock it.';

  @override
  String get keepAliveOpenSettingsAction => 'Open battery settings';

  @override
  String get keepAliveOpenAutoStartAction => 'Open auto launch settings';

  @override
  String get keepAliveDoneAction => 'Done';

  @override
  String get keepAliveLaterAction => 'Do this later';

  @override
  String get keepAliveRetryAction => 'Retry';

  @override
  String get keepAliveError => 'Could not access device settings. Try again.';

  @override
  String get waterCardTitle => 'Water today';

  @override
  String waterCardSummary(int glassGoal, String amount, String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      glassGoal,
      locale: localeName,
      other: '$amount of $goal L · $count of $glassGoal glasses',
      one: '$amount of $goal L · $count of 1 glass',
    );
    return '$_temp0';
  }

  @override
  String waterCardPercentValue(int percent) {
    return '$percent%';
  }

  @override
  String waterCardAddAction(int ml) {
    return '+$ml ml';
  }

  @override
  String waterCardUndoAction(int ml) {
    return 'Undo $ml ml';
  }

  @override
  String get waterCardUndoEmptyAction => 'Undo';

  @override
  String get waterCardCloseAction => 'Close';

  @override
  String get waterCardUnavailableError => 'Can\'t read today\'s water. Trying again soon.';

  @override
  String get waterCardSaveError => 'Couldn\'t save the change. Please try again.';

  @override
  String get reminderCardWaterTitle => 'Time for water';

  @override
  String reminderCardWaterSummary(String amount, String goal) {
    return '$amount of $goal L today';
  }

  @override
  String reminderCardWaterLastGlassSummary(String amount, String goal, String duration) {
    return '$amount of $goal L today · last glass $duration ago';
  }

  @override
  String reminderCardWaterAddAction(int ml) {
    return '+$ml ml';
  }

  @override
  String get reminderCardEyeBreakTitle => 'Rest your eyes';

  @override
  String get reminderCardEyeBreakBody => 'Look at something 6 m away for 20 seconds.';

  @override
  String get reminderCardStandUpTitle => 'Time to stand up';

  @override
  String get reminderCardStandUpBody => 'Stretch or walk around for a few minutes.';

  @override
  String get reminderCardBedtimeTitle => 'Time for bed';

  @override
  String get reminderCardBedtimeBody => 'Put the screens away and get some rest.';

  @override
  String get reminderCardDoneAction => 'Done';

  @override
  String reminderCardSnoozeAction(int minutes) {
    return 'Snooze $minutes min';
  }

  @override
  String get reminderCardSkipAction => 'Skip';

  @override
  String reminderCardAutoDismissHint(int minutes) {
    return 'Auto-dismisses after $minutes min · logged as missed';
  }

  @override
  String get reminderCardSaveError => 'Couldn\'t save your answer. Please try again.';

  @override
  String get reminderWaterLabel => 'Water';

  @override
  String get reminderEyeBreakLabel => 'Eye break 20-20-20';

  @override
  String get reminderStandUpLabel => 'Stand up';

  @override
  String get reminderBedtimeLabel => 'Bedtime';

  @override
  String get settingsRemindersNavLabel => 'Reminders';

  @override
  String get settingsRemindersTitle => 'Reminders';

  @override
  String settingsRemindersIntervalSummary(int minutes) {
    return 'Every $minutes min';
  }

  @override
  String settingsRemindersDailySummary(String time) {
    return 'Daily $time';
  }

  @override
  String get settingsRemindersOffSummary => 'Off';

  @override
  String get settingsRemindersIntervalLabel => 'Every';

  @override
  String settingsRemindersIntervalOption(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsRemindersDailyTimeLabel => 'Time';

  @override
  String get settingsRemindersActiveHoursLabel => 'Active hours';

  @override
  String get settingsRemindersAllDayLabel => 'All day';

  @override
  String get settingsRemindersFromLabel => 'From';

  @override
  String get settingsRemindersToLabel => 'To';

  @override
  String get settingsRemindersLoadError => 'Couldn\'t read the reminders.';

  @override
  String get settingsRemindersSaveError => 'Couldn\'t save the reminder. Please try again.';

  @override
  String get settingsRemindersGoalLabel => 'Daily goal';

  @override
  String settingsRemindersGoalValue(String amount) {
    return '$amount L';
  }

  @override
  String get settingsRemindersGoalPlaceholder => '--';

  @override
  String get settingsRemindersGoalDecreaseAction => 'Decrease goal';

  @override
  String get settingsRemindersGoalIncreaseAction => 'Increase goal';

  @override
  String get settingsRemindersGlassLabel => 'Glass';

  @override
  String settingsRemindersGlassOption(int ml) {
    return '$ml ml';
  }

  @override
  String get settingsRemindersWaterSaveError => 'Couldn\'t save the water settings. Please try again.';
}
