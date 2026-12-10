import 'package:flutter/material.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';

// A pill button in the Home quick action row. Without onPressed it is disabled but drawn the same.
final class HomeQuickActionWidget extends StatelessWidget {
  const HomeQuickActionWidget({required this.icon, required this.label, this.onPressed, super.key});

  final IconData icon;
  final String label;
  final void Function()? onPressed;

  // Canvas sizes, scaled with the screen.
  static const double _height = 44.0;
  static const double _iconSize = 16.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final layout = context.gdLayout;

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: layout.scaled(_iconSize)),
      label: Text(label, maxLines: 1, softWrap: false),
      style: OutlinedButton.styleFrom(
        backgroundColor: colors.surface,
        disabledBackgroundColor: colors.surface,
        disabledForegroundColor: colors.text,
        disabledIconColor: colors.text,
        foregroundColor: colors.text,
        iconColor: colors.text,
        minimumSize: Size.fromHeight(layout.scaled(_height)),
        padding: const EdgeInsets.symmetric(horizontal: GDSpacing.s),
        shape: const StadiumBorder(),
        side: BorderSide(color: colors.lineStrong),
        textStyle: context.gdTextStyles.label,
      ),
    );
  }
}
