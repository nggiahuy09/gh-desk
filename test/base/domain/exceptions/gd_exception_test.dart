import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/l10n/gd_strings.dart';

void main() {
  final error = StateError('disk full');

  test('an unknown failure shows the generic message in en and vi', () {
    final exception = GDUnknownException(error, StackTrace.current);

    expect(exception.getMessage(lookupGDLocalizations(const Locale('en'))), 'Something went wrong. Please try again.');
    expect(exception.getMessage(lookupGDLocalizations(const Locale('vi'))), 'Đã có lỗi xảy ra. Vui lòng thử lại.');
  });

  test('network and server failures show their own message in en and vi', () {
    final en = lookupGDLocalizations(const Locale('en'));
    final vi = lookupGDLocalizations(const Locale('vi'));

    expect(GDNetworkException(error, StackTrace.empty).getMessage(en), "Couldn't connect. Check the internet connection and try again.");
    expect(GDNetworkException(error, StackTrace.empty).getMessage(vi), 'Không kết nối được. Vui lòng kiểm tra mạng rồi thử lại.');
    expect(GDServerException(error, StackTrace.empty).getMessage(en), "The service isn't responding right now. Please try again later.");
    expect(GDServerException(error, StackTrace.empty).getMessage(vi), 'Dịch vụ đang không phản hồi. Vui lòng thử lại sau.');
  });

  test('location failures show their own message in en and vi', () {
    final en = lookupGDLocalizations(const Locale('en'));
    final vi = lookupGDLocalizations(const Locale('vi'));

    expect(GDLocationPermissionException(error, StackTrace.empty).getMessage(en), 'Allow location access, or choose a city in Settings.');
    expect(GDLocationPermissionException(error, StackTrace.empty).getMessage(vi), 'Hãy cho phép truy cập vị trí, hoặc chọn thành phố trong Cài đặt.');
    expect(GDLocationServiceException(error, StackTrace.empty).getMessage(en), 'Location is turned off. Turn it on, or choose a city in Settings.');
    expect(GDLocationServiceException(error, StackTrace.empty).getMessage(vi), 'Định vị đang tắt. Hãy bật định vị, hoặc chọn thành phố trong Cài đặt.');
    expect(GDLocationUnavailableException(error, StackTrace.empty).getMessage(en), "Couldn't find where you are. Try again, or choose a city in Settings.");
    expect(GDLocationUnavailableException(error, StackTrace.empty).getMessage(vi), 'Không xác định được vị trí. Hãy thử lại, hoặc chọn thành phố trong Cài đặt.');
  });

  test('missing usage access shows its own message in en and vi', () {
    final exception = GDUsageAccessException(error, StackTrace.empty);

    expect(exception.getMessage(lookupGDLocalizations(const Locale('en'))), 'Allow usage access in the phone settings to see mobile data.');
    expect(exception.getMessage(lookupGDLocalizations(const Locale('vi'))), 'Hãy cho phép truy cập dữ liệu sử dụng trong cài đặt điện thoại để xem dung lượng di động.');
  });

  test('hotspot failures show their own message in en and vi', () {
    final en = lookupGDLocalizations(const Locale('en'));
    final vi = lookupGDLocalizations(const Locale('vi'));

    expect(GDHotspotAccessException(error, StackTrace.empty).getMessage(en), "Switch on GH Deck in the phone's Accessibility settings to use the hotspot button.");
    expect(GDHotspotAccessException(error, StackTrace.empty).getMessage(vi), 'Hãy bật GH Deck trong Hỗ trợ tiếp cận của điện thoại để dùng nút điểm phát.');
    expect(GDHotspotNotChangedException(error, StackTrace.empty).getMessage(en), "The hotspot didn't change. Please try again.");
    expect(GDHotspotNotChangedException(error, StackTrace.empty).getMessage(vi), 'Điểm phát chưa thay đổi. Vui lòng thử lại.');
    expect(GDHotspotPhoneLockedException(error, StackTrace.empty).getMessage(en), 'Unlock the phone, then try again.');
    expect(GDHotspotPhoneLockedException(error, StackTrace.empty).getMessage(vi), 'Hãy mở khóa điện thoại rồi thử lại.');
    expect(GDHotspotSwitchLockedException(error, StackTrace.empty).getMessage(en), "The phone won't let the hotspot be switched right now. If Data Saver is on, turn it off.");
    expect(GDHotspotSwitchLockedException(error, StackTrace.empty).getMessage(vi), 'Điện thoại đang không cho đổi điểm phát. Nếu Trình tiết kiệm dữ liệu đang bật, hãy tắt đi.');
    expect(GDHotspotUnavailableException(error, StackTrace.empty).getMessage(en), "GH Deck can't switch the hotspot on this phone.");
    expect(GDHotspotUnavailableException(error, StackTrace.empty).getMessage(vi), 'GH Deck không đổi được điểm phát trên máy này.');
  });

  test('failures of different kinds with the same error are not equal', () {
    expect(GDNetworkException(error, StackTrace.empty), isNot(GDServerException(error, StackTrace.empty)));
  });

  test('two failures with the same error are equal whatever their stack trace', () {
    expect(GDUnknownException(error, StackTrace.empty), GDUnknownException(error, StackTrace.current));
    expect(GDUnknownException(error, StackTrace.empty), isNot(GDUnknownException(StateError('other'), StackTrace.empty)));
  });
}
