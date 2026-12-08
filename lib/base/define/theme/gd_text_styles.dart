import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'gd_colors.dart';

final class GDTextStyles extends ThemeExtension<GDTextStyles> {
  const GDTextStyles({
    required this.body,
    required this.clock,
    required this.display,
    required this.label,
    required this.mono,
    required this.title,
    required this.value,
  });

  // Serif numbers keep tabular figures so digits never shift width while they tick.
  factory GDTextStyles.from(GDColors colors) => GDTextStyles(
    body: GoogleFonts.beVietnamPro(color: colors.text, fontSize: 14.0, fontWeight: FontWeight.w400, height: 1.5),
    clock: GoogleFonts.sourceSerif4(color: colors.text, fontFeatures: _tabular, fontSize: 112.0, fontWeight: FontWeight.w300, height: 1.0, letterSpacing: -2.0),
    display: GoogleFonts.sourceSerif4(color: colors.text, fontFeatures: _tabular, fontSize: 40.0, fontWeight: FontWeight.w300, height: 1.2),
    label: GoogleFonts.beVietnamPro(color: colors.text, fontSize: 12.0, fontWeight: FontWeight.w500, height: 1.4),
    mono: GoogleFonts.jetBrainsMono(color: colors.text, fontSize: 11.0, fontWeight: FontWeight.w400, height: 1.4),
    title: GoogleFonts.sourceSerif4(color: colors.text, fontFeatures: _tabular, fontSize: 20.0, fontWeight: FontWeight.w500, height: 1.2),
    value: GoogleFonts.sourceSerif4(color: colors.text, fontFeatures: _tabular, fontSize: 28.0, fontWeight: FontWeight.w400, height: 1.2),
  );

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  // Rows and descriptions; sans 400/14.
  final TextStyle body;
  // Home clock; serif 300/112.
  final TextStyle clock;
  // Lock page titles; serif 300/40.
  final TextStyle display;
  // Tile labels and metadata; sans 500/12.
  final TextStyle label;
  // Units, IDs, diagnostics; mono 400/11.
  final TextStyle mono;
  // Settings section titles; serif 500/20.
  final TextStyle title;
  // Tile values; serif 400/28.
  final TextStyle value;

  @override
  GDTextStyles copyWith({TextStyle? body, TextStyle? clock, TextStyle? display, TextStyle? label, TextStyle? mono, TextStyle? title, TextStyle? value}) => GDTextStyles(
    body: body ?? this.body,
    clock: clock ?? this.clock,
    display: display ?? this.display,
    label: label ?? this.label,
    mono: mono ?? this.mono,
    title: title ?? this.title,
    value: value ?? this.value,
  );

  @override
  GDTextStyles lerp(GDTextStyles? other, double t) => other == null
      ? this
      : GDTextStyles(
          body: TextStyle.lerp(body, other.body, t)!,
          clock: TextStyle.lerp(clock, other.clock, t)!,
          display: TextStyle.lerp(display, other.display, t)!,
          label: TextStyle.lerp(label, other.label, t)!,
          mono: TextStyle.lerp(mono, other.mono, t)!,
          title: TextStyle.lerp(title, other.title, t)!,
          value: TextStyle.lerp(value, other.value, t)!,
        );
}
