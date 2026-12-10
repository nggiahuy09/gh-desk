import 'package:flutter/material.dart';

final class GDColors extends ThemeExtension<GDColors> {
  const GDColors({
    required this.background,
    required this.clay,
    required this.error,
    required this.fill,
    required this.line,
    required this.lineStrong,
    required this.ok,
    required this.pageDot,
    required this.surface,
    required this.text,
    required this.textSecondary,
    required this.textTertiary,
    required this.warn,
  });

  static const lock = GDColors(
    background: Color(0xFF000000),
    clay: Color(0xFFD97757),
    error: Color(0xFFE8705F),
    fill: Color(0xFF262624),
    line: Color(0xFF262624),
    lineStrong: Color(0xFF30302E),
    ok: Color(0xFF8DB57A),
    pageDot: Color(0xFF4D4C48),
    surface: Color(0xFF141413),
    text: Color(0xFFFAF9F5),
    textSecondary: Color(0xFFB0AEA5),
    textTertiary: Color(0xFF87867F),
    warn: Color(0xFFE0B25A),
  );

  static const settings = GDColors(
    background: Color(0xFFFAF9F5),
    clay: Color(0xFFD97757),
    error: Color(0xFFB5412E),
    fill: Color(0xFFF0EEE6),
    line: Color(0xFFDEDCD1),
    lineStrong: Color(0xFFDEDCD1),
    ok: Color(0xFF4F7F3C),
    pageDot: Color(0xFFDEDCD1),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF141413),
    textSecondary: Color(0xFF5E5D59),
    textTertiary: Color(0xFF73726C),
    warn: Color(0xFF8F6A12),
  );

  final Color background;
  // Claude quota data only.
  final Color clay;
  final Color error;
  // Selected segment, pressed row.
  final Color fill;
  final Color line;
  // Control borders, dashed stale tiles.
  final Color lineStrong;
  final Color ok;
  // Page indicator dots other than the current page.
  final Color pageDot;
  final Color surface;
  final Color text;
  final Color textSecondary;
  // Tile labels, units, chevrons.
  final Color textTertiary;
  final Color warn;

  @override
  GDColors copyWith({
    Color? background,
    Color? clay,
    Color? error,
    Color? fill,
    Color? line,
    Color? lineStrong,
    Color? ok,
    Color? pageDot,
    Color? surface,
    Color? text,
    Color? textSecondary,
    Color? textTertiary,
    Color? warn,
  }) => GDColors(
    background: background ?? this.background,
    clay: clay ?? this.clay,
    error: error ?? this.error,
    fill: fill ?? this.fill,
    line: line ?? this.line,
    lineStrong: lineStrong ?? this.lineStrong,
    ok: ok ?? this.ok,
    pageDot: pageDot ?? this.pageDot,
    surface: surface ?? this.surface,
    text: text ?? this.text,
    textSecondary: textSecondary ?? this.textSecondary,
    textTertiary: textTertiary ?? this.textTertiary,
    warn: warn ?? this.warn,
  );

  @override
  GDColors lerp(GDColors? other, double t) => other == null
      ? this
      : GDColors(
          background: Color.lerp(background, other.background, t)!,
          clay: Color.lerp(clay, other.clay, t)!,
          error: Color.lerp(error, other.error, t)!,
          fill: Color.lerp(fill, other.fill, t)!,
          line: Color.lerp(line, other.line, t)!,
          lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
          ok: Color.lerp(ok, other.ok, t)!,
          pageDot: Color.lerp(pageDot, other.pageDot, t)!,
          surface: Color.lerp(surface, other.surface, t)!,
          text: Color.lerp(text, other.text, t)!,
          textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
          textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
          warn: Color.lerp(warn, other.warn, t)!,
        );
}
