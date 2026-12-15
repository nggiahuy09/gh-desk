import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../base/routes/router.dart';
import '../../../../../l10n/gd_formatters.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';
import '../../../../shared/location/domain/entities/location_entity.dart';
import '../../../../shared/permissions/domain/entities/permission_kind_enum.dart';
import '../../../battery/domain/entities/battery_entity.dart';
import '../../../battery/presentation/blocs/battery/battery_bloc.dart';
import '../../../clock/presentation/blocs/clock_bloc.dart';
import '../../../weather/domain/entities/air_quality_entity.dart';
import '../../../weather/domain/entities/current_weather_entity.dart';
import '../../../weather/domain/entities/weather_temperature_unit_enum.dart';
import '../../../weather/presentation/blocs/weather/weather_bloc.dart';
import '../home_preview_data.dart';

// Left Home column: status row, clock and date, then weather and battery.
final class HomeClockPanelWidget extends StatelessWidget {
  const HomeClockPanelWidget({required this.preview, super.key});

  final HomePreviewData preview;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final textStyles = context.gdTextStyles;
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
          child: const Padding(
            padding: EdgeInsets.only(top: GDSpacing.m),
            child: Column(
              spacing: GDSpacing.s,
              children: [
                _WeatherRow(),
                _BatteryRow(),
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

// The weather from the WeatherBloc HomePage provides: loading, a reason it is missing, or the weather, dimmed when stale.
final class _WeatherRow extends StatelessWidget {
  const _WeatherRow();

  void _onPermissionTap(BuildContext context) => context.push<bool>(GDRoutes.permissionGuideOf(PermissionKind.location));

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return BlocBuilder<WeatherBloc, WeatherState>(
      builder: (_, state) => switch (state) {
        WeatherLoadingState() => _InfoRow(icon: RemixIcons.cloud_line, caption: strings.homeWeatherLoading, value: strings.homeTemperaturePlaceholder, isDimmed: true),
        WeatherLoadErrorState(:final reason) => _InfoRow(
          icon: reason.isLocationPermission ? RemixIcons.map_pin_line : RemixIcons.cloud_off_line,
          caption: reason.caption.call(strings),
          value: strings.homeTemperaturePlaceholder,
          isDimmed: true,
          onTap: reason.isLocationPermission ? () => _onPermissionTap(context) : null,
        ),
        WeatherLoadedState(:final airQuality, :final location, :final unit, :final weather) => _LoadedWeatherRow(
          airQuality: airQuality,
          location: location,
          weather: weather,
          unit: unit,
        ),
      },
    );
  }
}

final class _LoadedWeatherRow extends StatelessWidget {
  const _LoadedWeatherRow({required this.location, required this.weather, required this.unit, this.airQuality});

  final AirQualityEntity? airQuality;
  final LocationEntity location;
  final CurrentWeatherEntity weather;
  final WeatherTemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final formats = context.gdFormats;
    final strings = context.gdStrings;
    final condition = weather.condition.label.call(strings);
    final place = switch (location) {
      CityLocationEntity(:final name) => name,
      DeviceLocationEntity() => strings.homeWeatherCurrentLocation,
    };
    final airQuality = this.airQuality;

    return _InfoRow(
      captionColor: weather.isStale ? colors.warn : null,
      icon: weather.condition.iconOf(isDay: weather.isDay),
      trailing: airQuality == null ? null : _AirQualityText(airQuality: airQuality),
      // A stale row says when it was fetched instead of where, so the caption still fits.
      caption: weather.isStale ? strings.homeWeatherStaleSummary(condition, formats.time(weather.fetchedAt)) : strings.homeWeatherSummary(condition, place),
      value: strings.homeTemperatureValue(unit.fromCelsius(weather.temperatureCelsius).round()),
      isDimmed: weather.isStale,
    );
  }
}

// "AQI 86", the number in its US AQI level colour; a stale reading drops the colour.
final class _AirQualityText extends StatelessWidget {
  const _AirQualityText({required this.airQuality});

  final AirQualityEntity airQuality;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final strings = context.gdStrings;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '${strings.homeAqiLabel} '),
          TextSpan(
            text: context.gdFormats.decimal(airQuality.usAqi, 0),
            style: TextStyle(color: airQuality.isStale ? colors.textTertiary : HomeStatusLevel.fromUsAqi(airQuality.usAqi).colorIn(colors)),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.gdTextStyles.label.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w400),
    );
  }
}

// The battery from the BatteryBloc HomePage provides: loading, unavailable, no battery, or the reading.
final class _BatteryRow extends StatelessWidget {
  const _BatteryRow();

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return BlocBuilder<BatteryBloc, BatteryState>(
      builder: (_, state) => switch (state) {
        BatteryLoadingState() => _InfoRow(icon: RemixIcons.battery_line, caption: strings.homeBatteryLoading, value: strings.homeBatteryPercentPlaceholder, isDimmed: true),
        BatteryUnavailableState() => _InfoRow(
          icon: RemixIcons.battery_line,
          caption: strings.homeBatteryUnavailableError,
          value: strings.homeBatteryPercentPlaceholder,
          isDimmed: true,
        ),
        BatteryLoadedState(:final battery) when !battery.isPresent => _InfoRow(
          icon: RemixIcons.battery_line,
          caption: strings.homeBatteryMissing,
          value: strings.homeBatteryPercentPlaceholder,
          isDimmed: true,
        ),
        BatteryLoadedState(:final battery) => _LoadedBatteryRow(battery: battery),
      },
    );
  }
}

// Colour only where the battery needs a look (HomeStatusLevel): the level when low or full, the caption when hot.
final class _LoadedBatteryRow extends StatelessWidget {
  const _LoadedBatteryRow({required this.battery});

  final BatteryEntity battery;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final formats = context.gdFormats;
    final strings = context.gdStrings;
    final chargeLevel = HomeStatusLevel.fromBatteryCharge(battery);
    final fullAt = battery.fullAt;
    final level = battery.level;
    // Picks the branch of the status select in homeBatteryCaption and homeBatteryStatus.
    final status = battery.chargeState.name;
    final temperature = battery.temperatureCelsius?.round();

    return _InfoRow(
      captionColor: HomeStatusLevel.fromBatteryTemperature(temperature, battery.health)?.colorIn(colors),
      icon: battery.chargeState.isCharging ? RemixIcons.battery_charge_line : (chargeLevel == HomeStatusLevel.error ? RemixIcons.battery_low_line : RemixIcons.battery_line),
      trailing: fullAt == null
          ? null
          : Text(
              strings.homeBatteryFullAt(formats.time(fullAt)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.gdTextStyles.label.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w400),
            ),
      valueColor: chargeLevel?.colorIn(colors),
      caption: temperature == null ? strings.homeBatteryStatus(status) : strings.homeBatteryCaption(status, temperature),
      value: level == null ? strings.homeBatteryPercentPlaceholder : strings.homeBatteryPercentValue(level),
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

// Icon, a serif value, a caption, and optional text at the far end; dimmed when the value is missing or stale,
// which wins over a status colour on the value.
final class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.caption,
    required this.value,
    this.captionColor,
    this.trailing,
    this.valueColor,
    this.isDimmed = false,
    this.onTap,
  });

  final Color? captionColor;
  final IconData icon;
  final Widget? trailing;
  final Color? valueColor;
  final String caption;
  final String value;
  final bool isDimmed;
  final void Function()? onTap;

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
    final iconColor = isDimmed ? colors.textTertiary : colors.text;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        spacing: GDSpacing.m,
        children: [
          Icon(icon, color: iconColor, size: layout.scaled(_iconSize)),
          Text(
            value,
            maxLines: 1,
            style: textStyles.value.copyWith(color: isDimmed ? iconColor : valueColor ?? iconColor, fontSize: layout.scaled(_valueFontSize), height: 1.0),
          ),
          Expanded(
            child: Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyles.label.copyWith(color: captionColor ?? colors.textSecondary, fontWeight: FontWeight.w400),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
