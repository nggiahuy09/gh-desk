import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/l10n/gd_formatters.dart';
import 'package:gh_deck/l10n/gd_strings.dart';

// Tuesday 8 and Wednesday 9 December 2026.
final _tuesday = DateTime(2026, 12, 8, 21, 30);
final _wednesday = DateTime(2026, 12, 9, 7, 5);

void main() {
  final en = GDFormatters(lookupGDLocalizations(const Locale('en')), GDHourFormat.twentyFourHour);
  final vi = GDFormatters(lookupGDLocalizations(const Locale('vi')), GDHourFormat.twentyFourHour);
  final en12 = GDFormatters(lookupGDLocalizations(const Locale('en')), GDHourFormat.twelveHour);
  final vi12 = GDFormatters(lookupGDLocalizations(const Locale('vi')), GDHourFormat.twelveHour);

  // The app gets its date names from here (any locale loads all of them), so the tests use the same data.
  setUpAll(() => GlobalMaterialLocalizations.delegate.load(const Locale('en')));

  group('long date', () {
    test('en', () => expect(en.longDate(_tuesday), 'Tuesday, 8 December'));
    test('vi', () => expect(vi.longDate(_tuesday), 'Thứ Ba, 8 tháng 12'));
    test('a Sunday in vi', () => expect(vi.longDate(DateTime(2026, 12, 13)), 'Chủ Nhật, 13 tháng 12'));
  });

  group('data size', () {
    const megabyte = 1024 * 1024;
    const gigabyte = 1024 * megabyte;

    for (final (bytes, inEnglish, inVietnamese) in [
      (0, '0\u00a0MB', '0\u00a0MB'),
      // The amount Android Settings showed as 42.73 MB.
      (44801622, '43\u00a0MB', '43\u00a0MB'),
      (1023 * megabyte, '1,023\u00a0MB', '1.023\u00a0MB'),
      // Rounds up to 1024 MB, so it is shown as 1 GB.
      (gigabyte - 1, '1.0\u00a0GB', '1,0\u00a0GB'),
      (1503238554, '1.4\u00a0GB', '1,4\u00a0GB'),
      ((9.94 * gigabyte).round(), '9.9\u00a0GB', '9,9\u00a0GB'),
      ((9.96 * gigabyte).round(), '10\u00a0GB', '10\u00a0GB'),
      (38 * gigabyte, '38\u00a0GB', '38\u00a0GB'),
    ]) {
      test('$bytes bytes', () {
        expect(en.dataSize(bytes), inEnglish);
        expect(vi.dataSize(bytes), inVietnamese);
      });
    }
  });

  group('megabits per second', () {
    for (final (bits, inEnglish, inVietnamese) in [
      (0, '0.0', '0,0'),
      (48200000, '48.2', '48,2'),
      (99960000, '100', '100'),
      (960400000, '960', '960'),
    ]) {
      test('$bits bits', () {
        expect(en.megabitsPerSecond(bits), inEnglish);
        expect(vi.megabitsPerSecond(bits), inVietnamese);
      });
    }
  });

  group('short date', () {
    test('en', () => expect(en.shortDate(_wednesday), 'Wed 9 Dec'));
    test('vi', () => expect(vi.shortDate(_wednesday), 'T4, 9/12'));
    test('a Sunday in vi', () => expect(vi.shortDate(DateTime(2026, 12, 13)), 'CN, 13/12'));
  });

  group('time', () {
    test('is 24 h with two-digit hours in en', () {
      expect(en.time(_tuesday), '21:30');
      expect(en.time(_wednesday), '07:05');
    });

    test('is the same in vi', () => expect(vi.time(_wednesday), '07:05'));

    test('12 h in en has no leading zero and an AM/PM marker', () {
      expect(en12.time(_tuesday), '9:30 PM');
      expect(en12.time(_wednesday), '7:05 AM');
    });

    test('12 h in vi uses SA/CH', () {
      expect(vi12.time(_tuesday), '9:30 CH');
      expect(vi12.time(_wednesday), '7:05 SA');
    });

    test('12 h shows midnight and noon as 12', () {
      expect(en12.time(DateTime(2026, 12, 9)), '12:00 AM');
      expect(en12.time(DateTime(2026, 12, 9, 12)), '12:00 PM');
    });

    test('midnight in 24 h starts the day at 00:00 and the date moves on', () {
      final midnight = DateTime(2026, 12, 8, 23, 59).add(const Duration(minutes: 1));
      expect(en.time(midnight), '00:00');
      expect(en.longDate(midnight), 'Wednesday, 9 December');
      expect(vi.longDate(midnight), 'Thứ Tư, 9 tháng 12');
    });
  });

  group('decimal', () {
    test('en uses a point', () {
      expect(en.decimal(1.25, 2), '1.25');
      expect(en.decimal(48.2, 1), '48.2');
    });

    test('vi uses a comma', () {
      expect(vi.decimal(1.25, 2), '1,25');
      expect(vi.decimal(48.2, 1), '48,2');
    });

    test('keeps exactly the digits asked for, rounding the rest', () {
      expect(en.decimal(2, 1), '2.0');
      expect(en.decimal(1.256, 2), '1.26');
      expect(vi.decimal(7, 0), '7');
    });

    test('groups thousands the local way', () {
      expect(en.decimal(12345.5, 1), '12,345.5');
      expect(vi.decimal(12345.5, 1), '12.345,5');
    });
  });

  group('duration', () {
    test('hours and minutes', () {
      expect(en.duration(const Duration(hours: 1, minutes: 52)), '1h 52m');
      expect(vi.duration(const Duration(hours: 1, minutes: 52)), '1g 52p');
    });

    test('days and hours, minutes left out', () {
      expect(en.duration(const Duration(days: 3, hours: 4, minutes: 59)), '3d 4h');
      expect(vi.duration(const Duration(days: 3, hours: 4, minutes: 59)), '3n 4g');
    });

    test('a zero second unit is left out', () {
      expect(en.duration(const Duration(days: 3, minutes: 20)), '3d');
      expect(vi.duration(const Duration(days: 3)), '3n');
      expect(en.duration(const Duration(hours: 2)), '2h');
      expect(vi.duration(const Duration(hours: 2)), '2g');
    });

    test('under an hour shows minutes, seconds dropped', () {
      expect(en.duration(const Duration(minutes: 52, seconds: 59)), '52m');
      expect(vi.duration(const Duration(minutes: 52)), '52p');
    });

    test('under a minute and negative durations show zero minutes', () {
      expect(en.duration(const Duration(seconds: 59)), '0m');
      expect(en.duration(Duration.zero), '0m');
      expect(vi.duration(const Duration(minutes: -5)), '0p');
    });
  });

  group('weekday initials, Monday first', () {
    test('en', () => expect(en.weekdayInitials, ['M', 'T', 'W', 'T', 'F', 'S', 'S']));
    test('vi', () => expect(vi.weekdayInitials, ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN']));
  });

  testWidgets('context.gdFormats follows the app language', (tester) async {
    late GDFormatters formats;
    await tester.pumpWidget(
      Localizations(
        delegates: GDLocalizations.localizationsDelegates,
        locale: const Locale('vi'),
        child: Builder(
          builder: (context) {
            formats = context.gdFormats;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(formats.duration(const Duration(hours: 1, minutes: 52)), '1g 52p');
  });
}
