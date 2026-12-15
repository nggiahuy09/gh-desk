import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../battery/domain/entities/battery_alert_preferences_entity.dart';
import '../../../battery/domain/entities/battery_charge_limit_enum.dart';
import '../../../battery/domain/entities/battery_hot_threshold_enum.dart';
import '../../../battery/presentation/blocs/battery_settings/battery_settings_bloc.dart';
import 'settings_segments_widget.dart';

// Settings › Battery, laid out like Weather: the hot battery alert on the left, the charged alert on the right,
// each with its switch and threshold. While the Battery alerts module does not run, a line says to turn it on.
final class SettingsBatterySectionWidget extends StatelessWidget {
  const SettingsBatterySectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final strings = context.gdStrings;
    final textStyles = context.gdTextStyles;
    final hintStyle = textStyles.label.copyWith(fontWeight: FontWeight.w400);

    return BlocListener<BatterySettingsBloc, BatterySettingsState>(
      listenWhen: (_, next) => next is BatterySettingsSaveErrorState,
      listener: (context, _) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.settingsBatterySaveError))),
      child: BlocBuilder<BatterySettingsBloc, BatterySettingsState>(
        builder: (_, state) => ListView(
          padding: const EdgeInsets.fromLTRB(GDSpacing.xl, GDSpacing.l, GDSpacing.xl, GDSpacing.xl),
          children: [
            Text(strings.settingsBatteryTitle, style: textStyles.value),
            ...switch (state) {
              BatterySettingsLoadErrorState() => [Text(strings.settingsBatteryLoadError, style: hintStyle.copyWith(color: colors.error))],
              BatterySettingsLoadedState() || BatterySettingsSavingState() || BatterySettingsSaveErrorState() when !state.isModuleActive => [
                Text(strings.settingsBatteryModuleOffHint, style: hintStyle.copyWith(color: colors.warn)),
              ],
              BatterySettingsLoadingState() || BatterySettingsLoadedState() || BatterySettingsSavingState() || BatterySettingsSaveErrorState() => const <Widget>[],
            },
            const SizedBox(height: GDSpacing.m),
            _AlertFields(preferences: state.preferences),
          ],
        ),
      ),
    );
  }
}

final class _AlertFields extends StatelessWidget {
  const _AlertFields({required this.preferences});

  final BatteryAlertPreferencesEntity preferences;

  // Every choice travels together, since they are saved together.
  void _onChange(
    BuildContext context, {
    BatteryChargeLimit? chargeLimit,
    BatteryHotThreshold? hotThreshold,
    bool? isChargedAlertOn,
    bool? isHotAlertOn,
  }) => context.read<BatterySettingsBloc>().add(
    BatterySettingsChangeEvent(
      chargeLimit: chargeLimit ?? preferences.chargeLimit,
      hotThreshold: hotThreshold ?? preferences.hotThreshold,
      isChargedAlertOn: isChargedAlertOn ?? preferences.isChargedAlertOn,
      isHotAlertOn: isHotAlertOn ?? preferences.isHotAlertOn,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: GDSpacing.l,
      children: [
        Expanded(
          child: _AlertField(
            options: SettingsSegmentsWidget(
              options: BatteryHotThreshold.values,
              selected: preferences.hotThreshold,
              onSelect: (threshold) => _onChange(context, hotThreshold: threshold),
              labelOf: (threshold) => strings.settingsBatteryCelsiusOption(threshold.celsius),
            ),
            label: strings.settingsBatteryHotLabel,
            optionsLabel: strings.settingsBatteryHotThresholdLabel,
            isOn: preferences.isHotAlertOn,
            onSwitch: ({required isOn}) => _onChange(context, isHotAlertOn: isOn),
          ),
        ),
        Expanded(
          child: _AlertField(
            options: SettingsSegmentsWidget(
              options: BatteryChargeLimit.values,
              selected: preferences.chargeLimit,
              onSelect: (limit) => _onChange(context, chargeLimit: limit),
              labelOf: (limit) => strings.settingsBatteryPercentOption(limit.percent),
            ),
            label: strings.settingsBatteryChargedLabel,
            optionsLabel: strings.settingsBatteryChargeLimitLabel,
            isOn: preferences.isChargedAlertOn,
            onSwitch: ({required isOn}) => _onChange(context, isChargedAlertOn: isOn),
          ),
        ),
      ],
    );
  }
}

// An alert's switch on a surface row, then its threshold choices; the choices stay usable while it is off.
final class _AlertField extends StatelessWidget {
  const _AlertField({required this.options, required this.label, required this.optionsLabel, required this.isOn, required this.onSwitch});

  final Widget options;
  final String label;
  final String optionsLabel;
  final bool isOn;
  final void Function({required bool isOn}) onSwitch;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final textStyles = context.gdTextStyles;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: GDSpacing.m,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.line),
            borderRadius: BorderRadius.circular(GDRadius.tile),
          ),
          child: MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: GDSpacing.m, vertical: GDSpacing.xs),
              child: Row(
                spacing: GDSpacing.m,
                children: [
                  Expanded(
                    child: Text(label, style: textStyles.body.copyWith(fontWeight: FontWeight.w500)),
                  ),
                  Switch(
                    value: isOn,
                    onChanged: (value) => onSwitch.call(isOn: value),
                  ),
                ],
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: GDSpacing.s,
          children: [
            Text(optionsLabel, style: textStyles.label.copyWith(color: colors.textSecondary)),
            options,
          ],
        ),
      ],
    );
  }
}
