import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'gd_strings.dart';

extension GDFormattersContext on BuildContext {
  GDFormatters get gdFormats => GDFormatters(gdStrings, GDHourFormat.twentyFourHour);
}

// Dates, numbers and durations in the app language, as LOCALIZATION.md › Formats shows them.
// Date names come from the date data GlobalMaterialLocalizations loads, so use it below a MaterialApp.
final class GDFormatters {
  const GDFormatters(this._strings, this._hourFormat);

  final GDLocalizations _strings;
  final GDHourFormat _hourFormat;

  String get _locale => _strings.localeName;

  // Monday first in every language: M T W T F S S, T2 … CN.
  List<String> get weekdayInitials {
    final initials = DateFormat(null, _locale).dateSymbols.STANDALONENARROWWEEKDAYS;
    return List.unmodifiable([...initials.skip(1), initials.first]);
  }

  // Tuesday, 8 December · Thứ Ba, 8 tháng 12
  String longDate(DateTime date) => DateFormat('EEEE, d MMMM', _locale).format(date);

  // Wed 9 Dec · T4, 9/12
  String shortDate(DateTime date) => DateFormat(
    switch (_locale) {
      'vi' => 'EEEEE, d/M',
      _ => 'EEE d MMM',
    },
    _locale,
  ).format(date);

  // 24 h: 09:41 · 21:30 in both languages. 12 h: 9:41 AM · 9:30 PM, 9:41 SA · 9:30 CH.
  String time(DateTime time) => DateFormat(_hourFormat.timePattern, _locale).format(time);

  // 1.25 · 1,25, always with exactly fractionDigits digits after the separator.
  String decimal(num value, int fractionDigits) => NumberFormat.decimalPatternDigits(locale: _locale, decimalDigits: fractionDigits).format(value);

  // The two largest units, a zero second unit left out: 3d 4h, 3d, 1h 52m, 2h, 52m, 0m.
  // Seconds are dropped, not rounded, and a negative duration shows as 0m.
  String duration(Duration duration) {
    final clamped = duration.isNegative ? Duration.zero : duration;
    final days = clamped.inDays;
    final hours = clamped.inHours % Duration.hoursPerDay;
    final minutes = clamped.inMinutes % Duration.minutesPerHour;
    if (days > 0) return hours > 0 ? _strings.appDurationDaysHours(days, hours) : _strings.appDurationDays(days);
    if (hours > 0) return minutes > 0 ? _strings.appDurationHoursMinutes(hours, minutes) : _strings.appDurationHours(hours);
    return _strings.appDurationMinutes(minutes);
  }
}

// How every time in the app shows its hours.
enum GDHourFormat {
  twentyFourHour('HH:mm'),
  twelveHour('h:mm a');

  const GDHourFormat(this.timePattern);

  // The intl pattern for hours and minutes; `a` is the localized AM/PM marker.
  final String timePattern;
}
