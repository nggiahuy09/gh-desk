import 'package:flutter/material.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';

// A pill button in the Home quick action row, filled while what it switches is on. Without onPressed it is disabled but drawn the same.
final class HomeQuickActionWidget extends StatelessWidget {
  const HomeQuickActionWidget({required this.icon, required this.label, this.isOn, this.onPressed, super.key});

  final IconData icon;
  final String label;
  // Null for a button that is no switch, or while its state is unknown.
  final bool? isOn;
  final void Function()? onPressed;

  // Canvas sizes, scaled with the screen.
  static const double _height = 44.0;
  static const double _iconSize = 16.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final layout = context.gdLayout;
    final isOn = this.isOn ?? false;
    final backgroundColor = isOn ? colors.text : colors.surface;
    final foregroundColor = isOn ? colors.background : colors.text;

    return MergeSemantics(
      child: Semantics(
        toggled: this.isOn,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: layout.scaled(_iconSize)),
          label: Text(label, maxLines: 1, softWrap: false),
          style: OutlinedButton.styleFrom(
            backgroundColor: backgroundColor,
            disabledBackgroundColor: backgroundColor,
            disabledForegroundColor: foregroundColor,
            disabledIconColor: foregroundColor,
            foregroundColor: foregroundColor,
            iconColor: foregroundColor,
            minimumSize: Size.fromHeight(layout.scaled(_height)),
            padding: const EdgeInsets.symmetric(horizontal: GDSpacing.s),
            shape: const StadiumBorder(),
            side: BorderSide(color: isOn ? colors.text : colors.lineStrong),
            textStyle: context.gdTextStyles.label,
          ),
        ),
      ),
    );
  }
}
