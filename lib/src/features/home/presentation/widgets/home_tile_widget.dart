import 'package:flutter/material.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';

// One Home data tile: label row, a large value with its unit, then an optional progress bar and caption. Tappable when onTap is given.
final class HomeTileWidget extends StatelessWidget {
  const HomeTileWidget({required this.label, required this.value, this.progressColor, this.trailing, this.caption, this.unit, this.progress, this.onTap, super.key});

  final Color? progressColor;
  // Small text at the end of the label row.
  final Widget? trailing;
  final String? caption;
  final String label;
  final String? unit;
  final String value;
  // 0–1; no bar when null.
  final double? progress;
  final void Function()? onTap;

  // Canvas sizes, scaled with the screen.
  static const double _barHeight = 3.0;
  static const double _horizontalPadding = 14.0;
  static const double _valueFontSize = 30.0;
  static const double _verticalPadding = 12.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final textStyles = context.gdTextStyles;
    final layout = context.gdLayout;
    // Small phones drop the caption, a secondary line, so the tile keeps its height.
    final caption = layout.breakpoint == GDLayoutBreakpoint.compact ? null : this.caption;
    final progress = this.progress;
    final unit = this.unit;
    final trailing = this.trailing;

    final tile = DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(GDRadius.tile),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: layout.scaled(_horizontalPadding), vertical: layout.scaled(_verticalPadding)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              spacing: GDSpacing.s,
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textStyles.label.copyWith(color: colors.textTertiary),
                  ),
                ),
                ?trailing,
              ],
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: value),
                  if (unit != null)
                    TextSpan(
                      text: ' $unit',
                      style: textStyles.mono.copyWith(color: colors.textTertiary),
                    ),
                ],
              ),
              maxLines: 1,
              style: textStyles.value.copyWith(fontSize: layout.scaled(_valueFontSize), height: 1.0),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: GDSpacing.s,
              children: [
                if (progress != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(GDRadius.pill),
                    child: LinearProgressIndicator(
                      backgroundColor: colors.line,
                      color: progressColor ?? colors.text,
                      minHeight: layout.scaled(_barHeight),
                      value: progress.clamp(0.0, 1.0),
                    ),
                  ),
                if (caption != null)
                  Text(
                    caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textStyles.label.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w400),
                  ),
              ],
            ),
          ],
        ),
      ),
    );

    if (onTap == null) return tile;
    return Semantics(
      button: true,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: tile),
    );
  }
}
