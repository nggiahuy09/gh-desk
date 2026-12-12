import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../base/routes/router.dart';
import '../../../../../l10n/gd_formatters.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/location/domain/entities/location_entity.dart';
import '../../../weather/domain/entities/weather_preferences_entity.dart';
import '../../../weather/domain/entities/weather_refresh_interval_enum.dart';
import '../../../weather/domain/entities/weather_temperature_unit_enum.dart';
import '../../../weather/presentation/blocs/weather_settings/weather_settings_bloc.dart';
import 'settings_segments_widget.dart';

// Settings › Weather, laid out like Display: the place on the left, the unit and refresh interval on the right.
final class SettingsWeatherSectionWidget extends StatelessWidget {
  const SettingsWeatherSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return BlocListener<WeatherSettingsBloc, WeatherSettingsState>(
      listenWhen: (_, next) => next is WeatherSettingsSaveErrorState,
      listener: (context, _) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.settingsWeatherSaveError))),
      child: BlocBuilder<WeatherSettingsBloc, WeatherSettingsState>(
        builder: (_, state) => ListView(
          padding: const EdgeInsets.fromLTRB(GDSpacing.xl, GDSpacing.l, GDSpacing.xl, GDSpacing.xl),
          children: [
            Text(strings.settingsWeatherTitle, style: context.gdTextStyles.value),
            ...switch (state) {
              WeatherSettingsLoadErrorState() => [
                Text(
                  strings.settingsWeatherLoadError,
                  style: context.gdTextStyles.label.copyWith(color: context.gdColors.error, fontWeight: FontWeight.w400),
                ),
              ],
              WeatherSettingsLoadingState() || WeatherSettingsLoadedState() || WeatherSettingsSavingState() || WeatherSettingsSaveErrorState() => const <Widget>[],
            },
            const SizedBox(height: GDSpacing.m),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: GDSpacing.l,
              children: [
                Expanded(child: _PlaceField(city: state.city)),
                Expanded(child: _PreferenceFields(preferences: state.preferences)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// The picked city, or Current location while the phone's position is used; a tap opens the city search.
final class _PlaceField extends StatelessWidget {
  const _PlaceField({this.city});

  final CityLocationEntity? city;

  void _onTap(BuildContext context) => context.push(GDRoutes.citySearch);

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final strings = context.gdStrings;
    final textStyles = context.gdTextStyles;
    final borderRadius = BorderRadius.circular(GDRadius.tile);
    final city = this.city;

    return _LabelledField(
      label: strings.settingsWeatherLocationLabel,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: colors.line),
        ),
        child: InkWell(
          borderRadius: borderRadius,
          onTap: () => _onTap(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: GDSpacing.m, vertical: GDSpacing.m),
            child: Row(
              spacing: GDSpacing.s,
              children: [
                Icon(city == null ? RemixIcons.map_pin_user_line : RemixIcons.map_pin_line, color: colors.textSecondary, size: GDSpacing.l),
                Expanded(
                  child: Text(city?.name ?? strings.settingsWeatherCurrentLocation, maxLines: 1, overflow: TextOverflow.ellipsis, style: textStyles.body),
                ),
                Icon(RemixIcons.arrow_right_s_line, color: colors.textSecondary, size: GDSpacing.l),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _PreferenceFields extends StatelessWidget {
  const _PreferenceFields({required this.preferences});

  final WeatherPreferencesEntity preferences;

  // Both choices travel together, since they are saved together.
  void _onChange(BuildContext context, {required WeatherRefreshInterval refreshInterval, required WeatherTemperatureUnit unit}) =>
      context.read<WeatherSettingsBloc>().add(WeatherSettingsChangeEvent(refreshInterval: refreshInterval, unit: unit));

  @override
  Widget build(BuildContext context) {
    final formats = context.gdFormats;
    final strings = context.gdStrings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: GDSpacing.m,
      children: [
        _LabelledField(
          label: strings.settingsWeatherUnitLabel,
          child: SettingsSegmentsWidget(
            options: WeatherTemperatureUnit.values,
            selected: preferences.unit,
            onSelect: (unit) => _onChange(context, refreshInterval: preferences.refreshInterval, unit: unit),
            labelOf: (unit) => unit.label.call(strings),
          ),
        ),
        _LabelledField(
          label: strings.settingsWeatherRefreshLabel,
          child: SettingsSegmentsWidget(
            options: WeatherRefreshInterval.values,
            selected: preferences.refreshInterval,
            onSelect: (interval) => _onChange(context, refreshInterval: interval, unit: preferences.unit),
            labelOf: (interval) => formats.duration(interval.duration),
          ),
        ),
      ],
    );
  }
}

final class _LabelledField extends StatelessWidget {
  const _LabelledField({required this.child, required this.label});

  final Widget child;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: GDSpacing.s,
    children: [
      Text(label, style: context.gdTextStyles.label.copyWith(color: context.gdColors.textSecondary)),
      child,
    ],
  );
}
