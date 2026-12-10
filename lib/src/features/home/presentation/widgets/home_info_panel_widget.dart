import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../base/routes/router.dart';
import '../../../../../l10n/gd_formatters.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';
import '../home_preview_data.dart';
import 'home_quick_action_widget.dart';
import 'home_tile_widget.dart';

// Right Home column: a 2×2 grid of data tiles above the quick action row.
final class HomeInfoPanelWidget extends StatelessWidget {
  const HomeInfoPanelWidget({required this.preview, super.key});

  final HomePreviewData preview;

  // Canvas gap between tiles and rows, scaled with the screen.
  static const double _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final textStyles = context.gdTextStyles;
    final formats = context.gdFormats;
    final strings = context.gdStrings;
    final gap = context.gdLayout.scaled(_gap);
    final tag = textStyles.mono.copyWith(color: colors.textTertiary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        Expanded(
          child: _TileRow(
            gap: gap,
            start: HomeTileWidget(
              progressColor: colors.clay,
              trailing: Text(
                strings.homeClaudeEstimateLabel,
                style: textStyles.label.copyWith(color: colors.clay, fontWeight: FontWeight.w400),
              ),
              caption: strings.homeClaudeResetsIn(formats.duration(preview.claudeResetsIn)),
              label: strings.homeClaudeTileLabel,
              unit: strings.homePercentUnit,
              value: formats.decimal(preview.claudePercent, 0),
              progress: preview.claudePercent / 100.0,
            ),
            end: HomeTileWidget(
              trailing: Text(strings.homeComputerSeenAgo(preview.computerSeenAgo.inSeconds), style: tag),
              caption: strings.homeComputerCaption(
                formats.decimal(preview.computerRamUsedGb, 1),
                formats.decimal(preview.computerRamTotalGb, 0),
                formats.duration(preview.computerUptime),
              ),
              label: preview.computerName,
              unit: strings.homeComputerCpuUnit,
              value: formats.decimal(preview.computerCpuPercent, 0),
            ),
          ),
        ),
        Expanded(
          child: _TileRow(
            gap: gap,
            start: HomeTileWidget(
              trailing: Text(strings.homeWaterGlasses(preview.waterGlasses, preview.waterGlassGoal), style: tag),
              caption: strings.homeWaterNextIn(preview.waterNextIn.inMinutes),
              label: strings.homeWaterTileLabel,
              unit: strings.homeWaterGoalUnit(formats.decimal(preview.waterGoalLiters, 1)),
              value: formats.decimal(preview.waterLiters, 2),
              progress: preview.waterGoalLiters > 0.0 ? preview.waterLiters / preview.waterGoalLiters : 0.0,
            ),
            end: HomeTileWidget(
              trailing: Text(preview.networkType, style: tag),
              caption: strings.homeNetworkCaption(formats.decimal(preview.networkTodayGb, 1), formats.decimal(preview.networkMonthGb, 0)),
              label: strings.homeNetworkTileLabel,
              unit: strings.homeNetworkSpeedUnit,
              value: formats.decimal(preview.networkDownMbps, 1),
            ),
          ),
        ),
        Row(
          spacing: gap,
          children: [
            Expanded(
              child: HomeQuickActionWidget(icon: RemixIcons.wifi_line, label: strings.homeHotspotAction),
            ),
            Expanded(
              child: HomeQuickActionWidget(icon: RemixIcons.apps_line, label: strings.homeAppsAction),
            ),
            Expanded(
              child: HomeQuickActionWidget(icon: RemixIcons.settings_3_line, label: strings.homeSettingsAction, onPressed: () => context.push(GDRoutes.settings)),
            ),
          ],
        ),
      ],
    );
  }
}

// Two tiles side by side, sharing the row's width.
final class _TileRow extends StatelessWidget {
  const _TileRow({required this.end, required this.start, required this.gap});

  final Widget end;
  final Widget start;
  final double gap;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: gap,
    children: [
      Expanded(child: start),
      Expanded(child: end),
    ],
  );
}
