// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'gd_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class GDLocalizationsVi extends GDLocalizations {
  GDLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'GH Deck';

  @override
  String get appUnknownError => 'Đã có lỗi xảy ra. Vui lòng thử lại.';

  @override
  String get appNetworkError => 'Không kết nối được. Vui lòng kiểm tra mạng rồi thử lại.';

  @override
  String get appServerError => 'Dịch vụ đang không phản hồi. Vui lòng thử lại sau.';

  @override
  String get appLocationPermissionError => 'Hãy cho phép truy cập vị trí, hoặc chọn thành phố trong Cài đặt.';

  @override
  String get appLocationServiceError => 'Định vị đang tắt. Hãy bật định vị, hoặc chọn thành phố trong Cài đặt.';

  @override
  String get appLocationUnavailableError => 'Không xác định được vị trí. Hãy thử lại, hoặc chọn thành phố trong Cài đặt.';

  @override
  String get appUsageAccessError => 'Hãy cho phép truy cập dữ liệu sử dụng trong cài đặt điện thoại để xem dung lượng di động.';

  @override
  String get appHotspotAccessError => 'Hãy bật GH Deck trong Hỗ trợ tiếp cận của điện thoại để dùng nút điểm phát.';

  @override
  String get appHotspotNotChangedError => 'Điểm phát chưa thay đổi. Vui lòng thử lại.';

  @override
  String get appHotspotPhoneLockedError => 'Hãy mở khóa điện thoại rồi thử lại.';

  @override
  String get appHotspotSwitchLockedError => 'Điện thoại đang không cho đổi điểm phát. Nếu Trình tiết kiệm dữ liệu đang bật, hãy tắt đi.';

  @override
  String get appHotspotUnavailableError => 'GH Deck không đổi được điểm phát trên máy này.';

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
    return '${minutes}p';
  }

  @override
  String appDurationHours(int hours) {
    return '${hours}g';
  }

  @override
  String appDurationHoursMinutes(int hours, int minutes) {
    return '${hours}g ${minutes}p';
  }

  @override
  String appDurationDays(int days) {
    return '${days}n';
  }

  @override
  String appDurationDaysHours(int days, int hours) {
    return '${days}n ${hours}g';
  }

  @override
  String get homeClockUnavailable => '--:--';

  @override
  String homeUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mới',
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
  String get homeWeatherCurrentLocation => 'Vị trí hiện tại';

  @override
  String homeWeatherStaleSummary(String condition, String time) {
    return '$condition · cập nhật $time';
  }

  @override
  String get homeWeatherLoading => 'Đang lấy thời tiết…';

  @override
  String get homeTemperaturePlaceholder => '--°';

  @override
  String get homeWeatherPermissionError => 'Cho phép vị trí để xem thời tiết';

  @override
  String get homeWeatherLocationOffError => 'Định vị đang tắt';

  @override
  String get homeWeatherLocationUnavailableError => 'Không xác định được vị trí';

  @override
  String get homeWeatherOfflineError => 'Mất mạng, chưa có thời tiết';

  @override
  String get homeWeatherUnavailableError => 'Không có dữ liệu thời tiết';

  @override
  String homeBatteryPercentValue(int percent) {
    return '$percent%';
  }

  @override
  String homeBatteryCaption(String status, int temperature) {
    String _temp0 = intl.Intl.selectLogic(
      status,
      {
        'charging': 'Đang sạc',
        'full': 'Đã đầy',
        'notCharging': 'Không sạc',
        'other': 'Đang dùng pin',
      },
    );
    return '$_temp0 · $temperature°C';
  }

  @override
  String homeBatteryStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(
      status,
      {
        'charging': 'Đang sạc',
        'full': 'Đã đầy',
        'notCharging': 'Không sạc',
        'other': 'Đang dùng pin',
      },
    );
    return '$_temp0';
  }

  @override
  String get homeBatteryPercentPlaceholder => '--%';

  @override
  String get homeBatteryLoading => 'Đang đọc pin…';

  @override
  String get homeBatteryUnavailableError => 'Không đọc được pin';

  @override
  String get homeBatteryMissing => 'Máy không có pin';

  @override
  String homeBatteryFullAt(String time) {
    return 'Đầy lúc ~$time';
  }

  @override
  String get homeClaudeTileLabel => 'Claude · 5 giờ';

  @override
  String get homeClaudeEstimateLabel => 'ước tính';

  @override
  String homeClaudeResetsIn(String duration) {
    return 'Làm mới sau $duration';
  }

  @override
  String get homePercentUnit => '%';

  @override
  String homeComputerSeenAgo(int seconds) {
    return '$seconds giây trước';
  }

  @override
  String get homeComputerCpuUnit => '% cpu';

  @override
  String homeComputerCaption(String used, String total, String uptime) {
    return 'RAM $used / $total GB · chạy $uptime';
  }

  @override
  String get homeWaterTileLabel => 'Nước';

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
    return 'Còn $amount L';
  }

  @override
  String get homeWaterGoalReached => 'Đã đủ mục tiêu';

  @override
  String get homeWaterPlaceholder => '--';

  @override
  String get homeWaterLoading => 'Đang đọc lượng nước…';

  @override
  String get homeWaterUnavailableError => 'Không đọc được lượng nước';

  @override
  String get homeNetworkTileLabel => 'Mạng';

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
    return 'Hôm nay $today · Tháng $month';
  }

  @override
  String get homeNetworkUsageLoading => 'Đang đọc dung lượng…';

  @override
  String get homeNetworkUsageAccessError => 'Cần quyền xem dung lượng';

  @override
  String get homeNetworkUsageUnavailableError => 'Không đọc được dung lượng';

  @override
  String get homeHotspotAction => 'Điểm phát';

  @override
  String get homeAppsAction => 'Ứng dụng';

  @override
  String get homeSettingsAction => 'Cài đặt';

  @override
  String get appsBackAction => 'Home';

  @override
  String get appsTitle => 'Ứng dụng';

  @override
  String appsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ứng dụng',
    );
    return '$_temp0';
  }

  @override
  String get appsLoading => 'Đang đọc danh sách ứng dụng…';

  @override
  String get appsEmptyBody => 'Máy này không có ứng dụng nào khác.';

  @override
  String get appsLoadError => 'Không đọc được danh sách ứng dụng.';

  @override
  String get appsRetryAction => 'Thử lại';

  @override
  String appsOpenError(String app) {
    return 'Không mở được $app. Có thể ứng dụng đã bị gỡ.';
  }

  @override
  String shellPageIndicatorLabel(int current, int total) {
    return 'Trang $current trên $total';
  }

  @override
  String get settingsBackAction => 'Màn chính';

  @override
  String get settingsModulesNavLabel => 'Tính năng';

  @override
  String get settingsModulesTitle => 'Tính năng';

  @override
  String settingsModulesSummary(int active, int total) {
    return 'Bật $active/$total · tắt = không chạy, ẩn trang';
  }

  @override
  String settingsModuleBlockedLabel(String module) {
    return 'Cần bật $module trước';
  }

  @override
  String get settingsModulesEmptyBody => 'Chưa có tính năng nào.';

  @override
  String get settingsModulesLoadError => 'Không tải được danh sách tính năng. Vui lòng thử lại.';

  @override
  String get settingsModuleToggleError => 'Không lưu được thay đổi. Vui lòng thử lại.';

  @override
  String get settingsDisplayNavLabel => 'Hiển thị';

  @override
  String get settingsDisplayTitle => 'Hiển thị';

  @override
  String get settingsAlwaysOnLabel => 'Luôn bật';

  @override
  String get settingsHomeButtonLabel => 'Nút Home';

  @override
  String get settingsHomeButtonOwnLabel => 'Mở GH Deck';

  @override
  String get settingsHomeButtonOtherLabel => 'Mở app khác';

  @override
  String get settingsHomeButtonOpenError => 'Không mở được cài đặt của máy. Vui lòng thử lại.';

  @override
  String get settingsLanguageLabel => 'Ngôn ngữ';

  @override
  String get settingsLanguageSystemLabel => 'Hệ thống';

  @override
  String get settingsLanguageEnglishLabel => 'EN';

  @override
  String get settingsLanguageVietnameseLabel => 'VI';

  @override
  String get settingsLanguageSaveError => 'Không đổi được ngôn ngữ. Vui lòng thử lại.';

  @override
  String get settingsWeatherNavLabel => 'Thời tiết';

  @override
  String get settingsWeatherTitle => 'Thời tiết';

  @override
  String get settingsWeatherLocationLabel => 'Vị trí';

  @override
  String get settingsWeatherCurrentLocation => 'Vị trí hiện tại';

  @override
  String get settingsWeatherUnitLabel => 'Đơn vị';

  @override
  String get settingsWeatherCelsiusLabel => '°C';

  @override
  String get settingsWeatherFahrenheitLabel => '°F';

  @override
  String get settingsWeatherRefreshLabel => 'Làm mới mỗi';

  @override
  String get settingsWeatherLoadError => 'Không đọc được cài đặt thời tiết.';

  @override
  String get settingsWeatherSaveError => 'Không lưu được cài đặt thời tiết. Vui lòng thử lại.';

  @override
  String settingsModuleNeedsPermissionLabel(String permission) {
    return 'Cần quyền $permission';
  }

  @override
  String get settingsModuleGrantAction => 'Cấp quyền';

  @override
  String get permissionNotificationAccessLabel => 'Truy cập thông báo';

  @override
  String get permissionNotificationAccessTitle => 'Cho GH Deck đọc thông báo';

  @override
  String get permissionNotificationAccessBody =>
      'Android chỉ cấp quyền này trong Cài đặt hệ thống, không qua hộp thoại. App ngân hàng và OTP luôn bị ẩn, không bao giờ gửi sang máy tính.';

  @override
  String get permissionLocationLabel => 'Vị trí';

  @override
  String get permissionLocationTitle => 'Cho GH Deck dùng vị trí';

  @override
  String get permissionLocationBody => 'Chỉ dùng để hiện thời tiết nơi bạn ở. Bạn cũng có thể nhập tên thành phố.';

  @override
  String get permissionBluetoothLabel => 'Thiết bị lân cận';

  @override
  String get permissionBluetoothTitle => 'Cho GH Deck tìm máy tính của bạn';

  @override
  String get permissionBluetoothBody => 'Bluetooth nối màn hình này với máy tính. Android gọi quyền này là Thiết bị lân cận.';

  @override
  String get permissionPostNotificationsLabel => 'Thông báo';

  @override
  String get permissionPostNotificationsTitle => 'Cho GH Deck gửi lời nhắc';

  @override
  String get permissionPostNotificationsBody => 'Lời nhắc hiện thành thông báo khi màn hình tắt hoặc bạn đang mở app khác.';

  @override
  String get permissionHotspotControlLabel => 'Công tắc điểm phát của GH Deck';

  @override
  String get permissionHotspotControlTitle => 'Cho GH Deck bật tắt điểm phát';

  @override
  String get permissionHotspotControlBody =>
      'Android không cho app tự bật điểm phát, nên GH Deck mở trang điểm phát trong Cài đặt, bấm công tắc rồi quay lại. Quyền này không dùng cho việc nào khác.';

  @override
  String get permissionGuideBackAction => 'Quay lại';

  @override
  String get permissionGuideNotGrantedNote => 'Chưa được cấp nên phần này vẫn tắt.';

  @override
  String get permissionGuideUnavailableNote => 'Máy này không cấp được quyền này nên phần này vẫn tắt.';

  @override
  String get permissionGuideRestrictedTitle => 'Cho phép cài đặt hạn chế';

  @override
  String get permissionGuideRestrictedBody => 'Android 13+ với app cài ngoài Play. Thông tin ứng dụng → ⋮ → Cho phép cài đặt hạn chế.';

  @override
  String permissionGuideTurnOnTitle(String permission) {
    return 'Bật $permission';
  }

  @override
  String get permissionGuideTurnOnSettingsBody => 'Tìm GH Deck trong danh sách và bật lên.';

  @override
  String get permissionGuideTurnOnPopupBody => 'Chọn Cho phép trong hộp thoại.';

  @override
  String get permissionGuideOpenSettingsAction => 'Mở cài đặt';

  @override
  String get permissionGuideAllowAction => 'Cho phép';

  @override
  String get permissionGuideComeBackTitle => 'Quay lại đây';

  @override
  String get permissionGuideComeBackBody => 'Quay về GH Deck, app sẽ tự kiểm tra lại.';

  @override
  String get permissionGuideNotNowAction => 'Để sau';

  @override
  String get permissionGuideCheckAgainAction => 'Kiểm tra lại';

  @override
  String get permissionGuideLoadError => 'Không kiểm tra được quyền. Vui lòng thử lại.';

  @override
  String get permissionGuideActionError => 'Không mở được màn hình hệ thống. Vui lòng thử lại.';

  @override
  String get weatherConditionPartlyCloudy => 'Ít mây';

  @override
  String get weatherConditionClear => 'Trời quang';

  @override
  String get weatherConditionMainlyClear => 'Hầu như quang';

  @override
  String get weatherConditionOvercast => 'Nhiều mây';

  @override
  String get weatherConditionFog => 'Sương mù';

  @override
  String get weatherConditionDrizzle => 'Mưa phùn';

  @override
  String get weatherConditionRain => 'Mưa';

  @override
  String get weatherConditionFreezingRain => 'Mưa băng';

  @override
  String get weatherConditionRainShowers => 'Mưa rào';

  @override
  String get weatherConditionSnow => 'Tuyết';

  @override
  String get weatherConditionSnowShowers => 'Mưa tuyết';

  @override
  String get weatherConditionThunderstorm => 'Dông';

  @override
  String get weatherConditionUnknown => 'Không rõ';

  @override
  String get citySearchFieldLabel => 'Tìm thành phố';

  @override
  String get citySearchBackAction => 'Quay lại';

  @override
  String get citySearchClearAction => 'Xoá';

  @override
  String get citySearchUseDeviceLocationAction => 'Dùng vị trí của tôi';

  @override
  String get citySearchSourceHint => 'Kết quả từ Open-Meteo · chạm để chọn';

  @override
  String get citySearchTypeHint => 'Gõ ít nhất 2 chữ';

  @override
  String get citySearchNoResults => 'Không tìm thấy nơi nào';

  @override
  String get citySearchOfflineError => 'Không kết nối được. Vui lòng kiểm tra mạng.';

  @override
  String get citySearchUnavailableError => 'Tìm kiếm đang không phản hồi. Vui lòng thử lại sau.';

  @override
  String get citySearchSaveError => 'Không lưu được vị trí. Vui lòng thử lại.';

  @override
  String get notificationAlertsChannelName => 'Cảnh báo';

  @override
  String get notificationAlertsChannelDescription => 'Cảnh báo từ GH Deck, như pin quá nóng hoặc đã sạc đầy.';

  @override
  String get batteryAlertsModuleTitle => 'Cảnh báo pin';

  @override
  String get batteryHotAlertTitle => 'Pin đang nóng';

  @override
  String batteryHotAlertBody(int temperature) {
    return '$temperature°C. Rút sạc hoặc để máy ở chỗ mát hơn.';
  }

  @override
  String get batteryOverheatAlertBody => 'Android báo pin đang quá nhiệt. Rút sạc hoặc để máy ở chỗ mát hơn.';

  @override
  String batteryChargedAlertTitle(int percent) {
    return 'Pin đã đạt $percent%';
  }

  @override
  String get batteryChargedAlertBody => 'Có thể rút sạc.';

  @override
  String get settingsBatteryNavLabel => 'Pin';

  @override
  String get settingsBatteryTitle => 'Pin';

  @override
  String get settingsBatteryModuleOffHint => 'Cảnh báo pin chưa chạy. Bật trong Tính năng và cho phép thông báo.';

  @override
  String get settingsBatteryHotLabel => 'Pin nóng';

  @override
  String get settingsBatteryHotThresholdLabel => 'Báo từ';

  @override
  String get settingsBatteryChargedLabel => 'Sạc đủ';

  @override
  String get settingsBatteryChargeLimitLabel => 'Báo khi đạt';

  @override
  String settingsBatteryCelsiusOption(int celsius) {
    return '$celsius°C';
  }

  @override
  String settingsBatteryPercentOption(int percent) {
    return '$percent%';
  }

  @override
  String get settingsBatteryLoadError => 'Không đọc được cài đặt pin.';

  @override
  String get settingsBatterySaveError => 'Không lưu được cài đặt pin. Vui lòng thử lại.';

  @override
  String get foregroundNotificationChannelName => 'Dịch vụ chạy nền';

  @override
  String get foregroundNotificationBody => 'GH Deck đang chạy nền';

  @override
  String get foregroundNotificationStopAction => 'Dừng';

  @override
  String get keepAliveTitle => 'Giữ GH Deck chạy nền';

  @override
  String get keepAliveBody => 'Thiết lập quyền chạy nền để GH Deck tiếp tục hoạt động khi màn hình tắt. Đánh dấu từng bước ColorOS sau khi thực hiện.';

  @override
  String get keepAliveBatteryTitle => 'Tối ưu pin';

  @override
  String get keepAliveBatteryBody => 'Tìm GH Deck trong phần tối ưu pin và chọn Không tối ưu hóa.';

  @override
  String get keepAliveBatteryEnabled => 'Đã tắt tối ưu pin cho GH Deck.';

  @override
  String get keepAliveAutoStartTitle => 'Tự khởi động';

  @override
  String get keepAliveAutoStartBody => 'Cho phép GH Deck tự khởi động trong cài đặt ColorOS.';

  @override
  String get keepAliveAutoStartFallback => 'Trong Cài đặt ColorOS, tìm Tự khởi động rồi bật GH Deck. Tên mục có thể khác tùy phiên bản.';

  @override
  String get keepAliveBackgroundTitle => 'Hoạt động nền';

  @override
  String get keepAliveBackgroundBody => 'Mở Thông tin ứng dụng của GH Deck, vào Mức sử dụng pin rồi cho phép hoạt động nền.';

  @override
  String get keepAliveRecentsTitle => 'Khóa trong đa nhiệm';

  @override
  String get keepAliveRecentsBody => 'Mở màn hình đa nhiệm rồi dùng menu trên thẻ GH Deck để khóa ứng dụng.';

  @override
  String get keepAliveOpenSettingsAction => 'Mở cài đặt pin';

  @override
  String get keepAliveOpenAutoStartAction => 'Mở cài đặt tự khởi động';

  @override
  String get keepAliveDoneAction => 'Xong';

  @override
  String get keepAliveLaterAction => 'Để sau';

  @override
  String get keepAliveRetryAction => 'Thử lại';

  @override
  String get keepAliveError => 'Không truy cập được cài đặt thiết bị. Hãy thử lại.';

  @override
  String get waterCardTitle => 'Nước hôm nay';

  @override
  String waterCardSummary(int glassGoal, String amount, String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      glassGoal,
      locale: localeName,
      other: '$amount / $goal L · $count / $glassGoal cốc',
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
    return 'Hoàn tác $ml ml';
  }

  @override
  String get waterCardUndoEmptyAction => 'Hoàn tác';

  @override
  String get waterCardCloseAction => 'Đóng';

  @override
  String get waterCardUnavailableError => 'Chưa đọc được lượng nước hôm nay. Ứng dụng sẽ tự thử lại.';

  @override
  String get waterCardSaveError => 'Không lưu được thay đổi. Vui lòng thử lại.';

  @override
  String get reminderCardWaterTitle => 'Đến giờ uống nước';

  @override
  String reminderCardWaterSummary(String amount, String goal) {
    return 'Hôm nay $amount / $goal L';
  }

  @override
  String reminderCardWaterLastGlassSummary(String amount, String goal, String duration) {
    return 'Hôm nay $amount / $goal L · cốc trước $duration';
  }

  @override
  String reminderCardWaterAddAction(int ml) {
    return '+$ml ml';
  }

  @override
  String get reminderCardEyeBreakTitle => 'Cho mắt nghỉ một chút';

  @override
  String get reminderCardEyeBreakBody => 'Nhìn vật cách khoảng 6 m trong 20 giây.';

  @override
  String get reminderCardStandUpTitle => 'Đến giờ đứng dậy';

  @override
  String get reminderCardStandUpBody => 'Vươn vai hoặc đi lại vài phút.';

  @override
  String get reminderCardBedtimeTitle => 'Đến giờ đi ngủ';

  @override
  String get reminderCardBedtimeBody => 'Cất màn hình và nghỉ ngơi thôi.';

  @override
  String get reminderCardDoneAction => 'Đã xong';

  @override
  String reminderCardSnoozeAction(int minutes) {
    return 'Hoãn $minutes phút';
  }

  @override
  String get reminderCardSkipAction => 'Bỏ qua';

  @override
  String reminderCardAutoDismissHint(int minutes) {
    return 'Tự ẩn sau $minutes phút · ghi là bỏ lỡ';
  }

  @override
  String get reminderCardSaveError => 'Không lưu được câu trả lời. Vui lòng thử lại.';

  @override
  String get reminderWaterLabel => 'Uống nước';

  @override
  String get reminderEyeBreakLabel => 'Nghỉ mắt 20-20-20';

  @override
  String get reminderStandUpLabel => 'Đứng dậy';

  @override
  String get reminderBedtimeLabel => 'Giờ ngủ';

  @override
  String get settingsRemindersNavLabel => 'Nhắc nhở';

  @override
  String get settingsRemindersTitle => 'Nhắc nhở';

  @override
  String settingsRemindersIntervalSummary(int minutes) {
    return 'Mỗi $minutes phút';
  }

  @override
  String settingsRemindersDailySummary(String time) {
    return 'Hằng ngày $time';
  }

  @override
  String get settingsRemindersOffSummary => 'Tắt';

  @override
  String get settingsRemindersIntervalLabel => 'Lặp lại';

  @override
  String settingsRemindersIntervalOption(int minutes) {
    return '$minutes phút';
  }

  @override
  String get settingsRemindersDailyTimeLabel => 'Giờ nhắc';

  @override
  String get settingsRemindersActiveHoursLabel => 'Giờ hoạt động';

  @override
  String get settingsRemindersAllDayLabel => 'Cả ngày';

  @override
  String get settingsRemindersFromLabel => 'Từ';

  @override
  String get settingsRemindersToLabel => 'Đến';

  @override
  String get settingsRemindersLoadError => 'Không đọc được nhắc nhở.';

  @override
  String get settingsRemindersSaveError => 'Không lưu được nhắc nhở. Vui lòng thử lại.';

  @override
  String get settingsRemindersGoalLabel => 'Mục tiêu ngày';

  @override
  String settingsRemindersGoalValue(String amount) {
    return '$amount L';
  }

  @override
  String get settingsRemindersGoalPlaceholder => '--';

  @override
  String get settingsRemindersGoalDecreaseAction => 'Giảm mục tiêu';

  @override
  String get settingsRemindersGoalIncreaseAction => 'Tăng mục tiêu';

  @override
  String get settingsRemindersGlassLabel => 'Mỗi cốc';

  @override
  String settingsRemindersGlassOption(int ml) {
    return '$ml ml';
  }

  @override
  String get settingsRemindersWaterSaveError => 'Không lưu được cài đặt nước. Vui lòng thử lại.';
}
