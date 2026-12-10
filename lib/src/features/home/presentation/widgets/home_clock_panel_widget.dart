import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../l10n/gd_formatters.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';
import '../../../clock/presentation/blocs/clock_bloc.dart';
import '../home_preview_data.dart';

// Left Home column: status row, clock and date, then weather and battery.
final class HomeClockPanelWidget extends StatelessWidget {
  const HomeClockPanelWidget({required this.preview, super.key});

  final HomePreviewData preview;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final textStyles = context.gdTextStyles;
    final formats = context.gdFormats;
    final strings = context.gdStrings;
    final secondary = textStyles.label.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w400);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          spacing: GDSpacing.m,
          children: [
            // The carrier shrinks only once the row is full, never to make room for empty space.
            Expanded(
              child: Row(
                spacing: GDSpacing.m,
                children: [
                  Flexible(
                    child: Text(preview.carrier, maxLines: 1, overflow: TextOverflow.ellipsis, style: secondary),
                  ),
                  _DotLabel(color: preview.isComputerLinked ? colors.ok : colors.textTertiary, label: preview.computerName),
                ],
              ),
            ),
            if (preview.unreadCount > 0) _DotLabel(color: colors.error, label: strings.homeUnreadCount(preview.unreadCount)),
          ],
        ),
        const _ClockTime(),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.line)),
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: GDSpacing.m),
            child: Column(
              spacing: GDSpacing.s,
              children: [
                _InfoRow(
                  icon: RemixIcons.sun_cloudy_line,
                  trailing: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${strings.homeAqiLabel} '),
                        TextSpan(
                          text: formats.decimal(preview.aqi, 0),
                          style: TextStyle(color: preview.aqiLevel.colorIn(colors)),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: secondary,
                  ),
                  caption: strings.homeWeatherSummary(preview.weatherCondition.call(strings), preview.city),
                  value: strings.homeTemperatureValue(preview.temperature),
                ),
                _InfoRow(
                  icon: preview.isCharging ? RemixIcons.battery_charge_line : RemixIcons.battery_line,
                  trailing: preview.isCharging
                      ? Text(strings.homeBatteryFullAt(formats.time(preview.batteryFullAt)), maxLines: 1, overflow: TextOverflow.ellipsis, style: secondary)
                      : null,
                  caption: preview.isCharging ? strings.homeBatteryChargingCaption(preview.batteryTemperature) : strings.homeBatteryDischargingCaption(preview.batteryTemperature),
                  value: strings.homeBatteryPercentValue(preview.batteryPercent),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// The time and date from the ClockBloc HomePage provides; only this part rebuilds on each tick.
final class _ClockTime extends StatelessWidget {
  const _ClockTime();

  // Canvas size, scaled with the screen.
  static const double _dateFontSize = 16.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final textStyles = context.gdTextStyles;
    final formats = context.gdFormats;
    final strings = context.gdStrings;
    final layout = context.gdLayout;

    return BlocBuilder<ClockBloc, ClockState>(
      builder: (_, state) {
        // Before the first tick or after a failed one the date line stays empty, so the layout does not jump.
        final now = switch (state) {
          ClockTickedState(:final now) => now,
          ClockLoadingState() || ClockTickErrorState() => null,
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: GDSpacing.xs,
          children: [
            Text(
              now == null ? strings.homeClockUnavailable : formats.time(now),
              maxLines: 1,
              style: textStyles.clock.copyWith(fontSize: layout.scaled(textStyles.clock.fontSize!)),
            ),
            Text(
              now == null ? '' : formats.longDate(now),
              style: textStyles.body.copyWith(color: colors.textSecondary, fontSize: layout.scaled(_dateFontSize)),
            ),
          ],
        );
      },
    );
  }
}

// A status dot and its label.
final class _DotLabel extends StatelessWidget {
  const _DotLabel({required this.color, required this.label});

  final Color color;
  final String label;

  static const double _dotSize = 6.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: GDSpacing.s,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: _dotSize),
        ),
        Text(
          label,
          maxLines: 1,
          style: context.gdTextStyles.label.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w400),
        ),
      ],
    );
  }
}

// Icon, a serif value, a caption, and optional text at the far end.
final class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.caption, required this.value, this.trailing});

  final IconData icon;
  final Widget? trailing;
  final String caption;
  final String value;

  // Canvas sizes, scaled with the screen.
  static const double _iconSize = 22.0;
  static const double _valueFontSize = 24.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final textStyles = context.gdTextStyles;
    final layout = context.gdLayout;
    // Small phones drop the trailing text, a secondary detail, so the caption keeps its room.
    final trailing = layout.breakpoint == GDLayoutBreakpoint.compact ? null : this.trailing;

    return Row(
      spacing: GDSpacing.m,
      children: [
        Icon(icon, color: colors.text, size: layout.scaled(_iconSize)),
        Text(value, maxLines: 1, style: textStyles.value.copyWith(fontSize: layout.scaled(_valueFontSize), height: 1.0)),
        Expanded(
          child: Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyles.label.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w400),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
