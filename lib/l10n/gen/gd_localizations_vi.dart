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
  String get appTagline => 'Biến điện thoại cũ thành màn hình phụ trên bàn.';

  @override
  String get appUnknownError => 'Đã có lỗi xảy ra. Vui lòng thử lại.';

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
  String get homeSettingsAction => 'Cài đặt';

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
  String get settingsLanguageLabel => 'Ngôn ngữ';

  @override
  String get settingsLanguageSystemLabel => 'Hệ thống';

  @override
  String get settingsLanguageEnglishLabel => 'EN';

  @override
  String get settingsLanguageVietnameseLabel => 'VI';

  @override
  String get settingsLanguageSaveError => 'Không đổi được ngôn ngữ. Vui lòng thử lại.';
}
