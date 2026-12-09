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

  test('two failures with the same error are equal whatever their stack trace', () {
    expect(GDUnknownException(error, StackTrace.empty), GDUnknownException(error, StackTrace.current));
    expect(GDUnknownException(error, StackTrace.empty), isNot(GDUnknownException(StateError('other'), StackTrace.empty)));
  });
}
