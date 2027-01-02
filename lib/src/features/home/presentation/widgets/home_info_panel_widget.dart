import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../base/routes/router.dart';
import '../../../../../l10n/gd_formatters.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';
import '../../../network/presentation/blocs/network_bloc.dart';
import '../../../water/presentation/blocs/water_bloc.dart';
import '../../../water/presentation/widgets/water_card_widget.dart';
import '../home_preview_data.dart';
import 'home_hotspot_action_widget.dart';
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
            start: const _WaterTile(),
            end: const _NetworkTile(),
          ),
        ),
        Row(
          spacing: gap,
          children: [
            Expanded(
              // Only Android can switch the hotspot; elsewhere the button stays disabled and HotspotBloc, created on first use, never starts.
              child: defaultTargetPlatform == TargetPlatform.android
                  ? const HomeHotspotActionWidget()
                  : HomeQuickActionWidget(icon: RemixIcons.wifi_line, label: strings.homeHotspotAction),
            ),
            Expanded(
              // Only Android lets an app list and open the others.
              child: HomeQuickActionWidget(
                icon: RemixIcons.apps_line,
                label: strings.homeAppsAction,
                onPressed: defaultTargetPlatform == TargetPlatform.android ? () => context.push(GDRoutes.apps) : null,
              ),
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

// Today's water from the WaterBloc HomePage provides; a tap opens the card that logs a glass.
final class _WaterTile extends StatelessWidget {
  const _WaterTile();

  @override
  Widget build(BuildContext context) {
    final formats = context.gdFormats;
    final strings = context.gdStrings;
    final tag = context.gdTextStyles.mono.copyWith(color: context.gdColors.textTertiary);

    return BlocBuilder<WaterBloc, WaterState>(
      // A failed save changes nothing here; the card shows it.
      buildWhen: (_, next) => next is! WaterSaveErrorState,
      builder: (_, state) {
        final intake = state.intake;
        if (intake == null) {
          return HomeTileWidget(
            caption: state is WaterLoadErrorState ? strings.homeWaterUnavailableError : strings.homeWaterLoading,
            label: strings.homeWaterTileLabel,
            value: strings.homeWaterPlaceholder,
            progress: 0.0,
          );
        }
        return HomeTileWidget(
          trailing: Text(strings.homeWaterGlasses(intake.glasses, intake.glassGoal), style: tag),
          caption: intake.remainingMl > 0 ? strings.homeWaterRemaining(formats.decimal(intake.remainingMl / 1000.0, 2)) : strings.homeWaterGoalReached,
          label: strings.homeWaterTileLabel,
          unit: strings.homeWaterGoalUnit(formats.decimal(intake.preferences.goalMl / 1000.0, 1)),
          value: formats.decimal(intake.totalMl / 1000.0, 2),
          progress: intake.progress,
          onTap: () => WaterCardWidget.show(context),
        );
      },
    );
  }
}

// The speed and the mobile data used from the NetworkBloc HomePage provides; each shows as soon as it is known.
final class _NetworkTile extends StatelessWidget {
  const _NetworkTile();

  @override
  Widget build(BuildContext context) {
    final formats = context.gdFormats;
    final strings = context.gdStrings;
    final tag = context.gdTextStyles.mono.copyWith(color: context.gdColors.textTertiary);

    return BlocBuilder<NetworkBloc, NetworkState>(
      builder: (_, state) {
        final speed = state.speed;
        final usage = state.usage;
        return HomeTileWidget(
          trailing: speed == null ? null : Text(strings.homeNetworkUploadSpeed(formats.megabitsPerSecond(speed.upBitsPerSecond)), style: tag),
          caption: usage == null
              ? state.usageErrorReason?.caption.call(strings) ?? strings.homeNetworkUsageLoading
              : strings.homeNetworkCaption(formats.dataSize(usage.todayBytes), formats.dataSize(usage.monthBytes)),
          label: strings.homeNetworkTileLabel,
          unit: speed == null ? null : strings.homeNetworkSpeedUnit,
          value: speed == null ? strings.homeNetworkSpeedPlaceholder : formats.megabitsPerSecond(speed.downBitsPerSecond),
        );
      },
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
