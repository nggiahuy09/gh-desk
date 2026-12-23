import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../base/define/theme/gd_dimens.dart';
import '../../../base/define/theme/gd_theme.dart';
import '../helpers/layout/gd_layout.dart';

// The outlined pill of the lock-screen cards; the primary one is filled, a secondary one has quieter text.
final class GDPillButtonWidget extends StatelessWidget {
  const GDPillButtonWidget({required this.label, super.key, this.isPrimary = false, this.isSecondary = false, this.onPressed});

  final String label;
  final bool isPrimary;
  final bool isSecondary;
  final void Function()? onPressed;

  // Never below the design system's 44 dp hit area on small screens.
  static const double _height = 44.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: isPrimary ? colors.text : null,
        disabledForegroundColor: colors.textTertiary,
        foregroundColor: switch (this) {
          _ when isPrimary => colors.background,
          _ when isSecondary => colors.textSecondary,
          _ => colors.text,
        },
        minimumSize: Size.fromHeight(math.max(context.gdLayout.scaled(_height), _height)),
        padding: const EdgeInsets.symmetric(horizontal: GDSpacing.s),
        shape: const StadiumBorder(),
        side: BorderSide(color: isPrimary ? colors.text : colors.lineStrong),
        textStyle: context.gdTextStyles.label,
      ),
      child: Text(label, maxLines: 1, softWrap: false),
    );
  }
}
