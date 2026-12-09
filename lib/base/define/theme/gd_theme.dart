import 'package:flutter/material.dart';

import 'gd_colors.dart';
import 'gd_text_styles.dart';

abstract final class GDTheme {
  static final ThemeData lock = _build(Brightness.dark, GDColors.lock);
  static final ThemeData settings = _build(Brightness.light, GDColors.settings);

  static ThemeData _build(Brightness brightness, GDColors colors) {
    final textStyles = GDTextStyles.from(colors);
    return ThemeData(
      extensions: [colors, textStyles],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.text,
        onPrimary: colors.background,
        secondary: colors.textSecondary,
        onSecondary: colors.background,
        error: colors.error,
        onError: colors.background,
        surface: colors.surface,
        onSurface: colors.text,
        onSurfaceVariant: colors.textSecondary,
        outline: colors.lineStrong,
        outlineVariant: colors.line,
      ),
      textTheme: TextTheme(
        displayLarge: textStyles.clock,
        displayMedium: textStyles.display,
        headlineSmall: textStyles.value,
        titleMedium: textStyles.title,
        bodyMedium: textStyles.body,
        labelMedium: textStyles.label,
        bodySmall: textStyles.mono,
      ),
      dividerColor: colors.line,
      scaffoldBackgroundColor: colors.background,
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStatePropertyAll(colors.surface),
        trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? colors.text : colors.line),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}

extension GDThemeContext on BuildContext {
  GDColors get gdColors => Theme.of(this).extension<GDColors>()!;

  GDTextStyles get gdTextStyles => Theme.of(this).extension<GDTextStyles>()!;
}
