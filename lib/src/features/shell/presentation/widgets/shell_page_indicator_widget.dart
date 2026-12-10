import 'package:flutter/material.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';

// A dot per page; the current page is a wider bar.
final class ShellPageIndicatorWidget extends StatelessWidget {
  const ShellPageIndicatorWidget({required this.currentIndex, required this.pageCount, super.key});

  final int currentIndex;
  final int pageCount;

  // Canvas sizes, scaled with the screen.
  static const double _currentWidth = 16.0;
  static const double _dotSize = 3.0;
  static const double _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final layout = context.gdLayout;
    final dotSize = layout.scaled(_dotSize);

    return Semantics(
      label: context.gdStrings.shellPageIndicatorLabel(currentIndex + 1, pageCount),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: layout.scaled(_gap),
          children: [
            for (var index = 0; index < pageCount; index++)
              AnimatedContainer(
                duration: GDMotion.page,
                curve: GDMotion.curve,
                width: index == currentIndex ? layout.scaled(_currentWidth) : dotSize,
                height: dotSize,
                decoration: BoxDecoration(color: index == currentIndex ? colors.text : colors.pageDot, borderRadius: BorderRadius.circular(dotSize)),
              ),
          ],
        ),
      ),
    );
  }
}
