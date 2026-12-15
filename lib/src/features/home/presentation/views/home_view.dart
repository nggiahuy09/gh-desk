import 'package:flutter/material.dart';

import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';
import '../home_preview_data.dart';
import '../widgets/home_clock_panel_widget.dart';
import '../widgets/home_info_panel_widget.dart';

// Two columns split by a hairline: clock, weather and battery on the left; tiles and quick actions on the right.
final class HomeView extends StatelessWidget {
  const HomeView({super.key});

  // Canvas sizes, scaled with the screen; the bottom padding leaves room for the page indicator.
  static const double _bottomPadding = 22.0;
  static const double _clockPanelWidth = 300.0;
  static const double _columnGap = 24.0;
  static const double _horizontalPadding = 24.0;
  static const double _topPadding = 20.0;

  @override
  Widget build(BuildContext context) {
    final layout = context.gdLayout;
    const preview = HomePreviewData.sample;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(layout.scaled(_horizontalPadding), layout.scaled(_topPadding), layout.scaled(_horizontalPadding), layout.scaled(_bottomPadding)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: layout.scaled(_columnGap),
          children: [
            SizedBox(
              width: layout.scaled(_clockPanelWidth),
              child: const HomeClockPanelWidget(preview: preview),
            ),
            VerticalDivider(color: context.gdColors.line, thickness: 1.0, width: 1.0),
            const Expanded(child: HomeInfoPanelWidget(preview: preview)),
          ],
        ),
      ),
    );
  }
}
