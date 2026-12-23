import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../base/routes/router.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/feature_registry/domain/entities/feature_status_entity.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';
import '../blocs/settings_modules_bloc.dart';
import '../widgets/settings_battery_section_widget.dart';
import '../widgets/settings_display_section_widget.dart';
import '../widgets/settings_reminders_section_widget.dart';
import '../widgets/settings_weather_section_widget.dart';

final class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

final class _SettingsViewState extends State<SettingsView> {
  _SettingsSection _section = _SettingsSection.modules;

  void _onSectionTap(_SettingsSection section) => setState(() => _section = section);

  // A grant switches the module on again; the bloc checks the permission once more before saving.
  Future<void> _onPermissionNeeded(BuildContext context, SettingsModulesState state) async {
    if (state is! SettingsModulePermissionNeededState) return;
    final isGranted = await context.push<bool>(GDRoutes.permissionGuideOf(state.permission));
    if (isGranted != true || !context.mounted) return;
    context.read<SettingsModulesBloc>().add(SettingsModuleToggleEvent(state.module, isEnabled: true));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return MultiBlocListener(
      listeners: [
        BlocListener<SettingsModulesBloc, SettingsModulesState>(
          listenWhen: (_, next) => next is SettingsModuleToggleErrorState,
          listener: (context, _) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(strings.settingsModuleToggleError))),
        ),
        BlocListener<SettingsModulesBloc, SettingsModulesState>(
          listenWhen: (_, next) => next is SettingsModulePermissionNeededState,
          listener: _onPermissionNeeded,
        ),
      ],
      child: Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SettingsNav(section: _section, onSectionTap: _onSectionTap),
            Expanded(
              child: SafeArea(
                left: false,
                child: switch (_section) {
                  _SettingsSection.modules => const _ModulesSection(),
                  _SettingsSection.display => const SettingsDisplaySectionWidget(),
                  _SettingsSection.reminders => const SettingsRemindersSectionWidget(),
                  _SettingsSection.weather => const SettingsWeatherSectionWidget(),
                  _SettingsSection.battery => const SettingsBatterySectionWidget(),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _SettingsNav extends StatelessWidget {
  const _SettingsNav({required this.section, required this.onSectionTap});

  final _SettingsSection section;
  final void Function(_SettingsSection) onSectionTap;

  // Pushed from Home it pops back; opened directly it has nothing to pop.
  void _onBackTap(BuildContext context) => context.canPop() ? context.pop() : context.go(GDRoutes.home);

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return ColoredBox(
      color: context.gdColors.fill,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: context.gdLayout.scaled(184.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: GDSpacing.s, vertical: GDSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: GDSpacing.xs,
              children: [
                _SettingsNavItem(label: strings.settingsBackAction, icon: RemixIcons.arrow_left_s_line, onTap: () => _onBackTap(context)),
                _SettingsNavItem(
                  label: strings.settingsModulesNavLabel,
                  isSelected: section == _SettingsSection.modules,
                  onTap: () => onSectionTap.call(_SettingsSection.modules),
                ),
                _SettingsNavItem(
                  label: strings.settingsDisplayNavLabel,
                  isSelected: section == _SettingsSection.display,
                  onTap: () => onSectionTap.call(_SettingsSection.display),
                ),
                _SettingsNavItem(
                  label: strings.settingsRemindersNavLabel,
                  isSelected: section == _SettingsSection.reminders,
                  onTap: () => onSectionTap.call(_SettingsSection.reminders),
                ),
                _SettingsNavItem(
                  label: strings.settingsWeatherNavLabel,
                  isSelected: section == _SettingsSection.weather,
                  onTap: () => onSectionTap.call(_SettingsSection.weather),
                ),
                _SettingsNavItem(
                  label: strings.settingsBatteryNavLabel,
                  isSelected: section == _SettingsSection.battery,
                  onTap: () => onSectionTap.call(_SettingsSection.battery),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _SettingsNavItem extends StatelessWidget {
  const _SettingsNavItem({required this.label, this.icon, this.isSelected = false, this.onTap});

  final IconData? icon;
  final String label;
  final bool isSelected;
  final void Function()? onTap;

  // Shorter than a list row, still an easy tap target.
  static const double _minHeight = 40.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final borderRadius = BorderRadius.circular(GDRadius.control);
    final color = isSelected || icon != null ? colors.text : colors.textSecondary;

    return Semantics(
      selected: isSelected,
      child: Material(
        color: isSelected ? colors.surface : Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: GDSpacing.s),
              child: Row(
                spacing: GDSpacing.s,
                children: [
                  if (icon != null) Icon(icon, color: color, size: GDSpacing.l),
                  Flexible(
                    child: Text(label, style: context.gdTextStyles.label.copyWith(color: color)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _ModulesSection extends StatelessWidget {
  const _ModulesSection();

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;
    final textStyles = context.gdTextStyles;

    return BlocBuilder<SettingsModulesBloc, SettingsModulesState>(
      builder: (_, state) {
        final statuses = state.statuses;
        return ListView(
          padding: const EdgeInsets.fromLTRB(GDSpacing.xl, GDSpacing.l, GDSpacing.xl, GDSpacing.xl),
          children: [
            Text(strings.settingsModulesTitle, style: textStyles.value),
            if (statuses.isNotEmpty)
              Text(
                strings.settingsModulesSummary(statuses.where((status) => status.isActive).length, statuses.length),
                style: textStyles.label.copyWith(color: context.gdColors.textSecondary, fontWeight: FontWeight.w400),
              ),
            if (GDRoutes.supportsKeepAlive)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(onPressed: () => context.push<void>(GDRoutes.keepAlive), child: Text(strings.keepAliveTitle)),
              ),
            const SizedBox(height: GDSpacing.m),
            switch (state) {
              SettingsModulesLoadingState() => const SizedBox.shrink(),
              SettingsModulesLoadErrorState() => _SectionMessage(text: strings.settingsModulesLoadError),
              SettingsModulesLoadedState() ||
              SettingsModuleToggleErrorState() ||
              SettingsModulePermissionNeededState() => statuses.isEmpty ? _SectionMessage(text: strings.settingsModulesEmptyBody) : _ModuleList(statuses: statuses),
            },
          ],
        );
      },
    );
  }
}

final class _SectionMessage extends StatelessWidget {
  const _SectionMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: context.gdTextStyles.body.copyWith(color: context.gdColors.textSecondary));
}

final class _ModuleList extends StatelessWidget {
  const _ModuleList({required this.statuses});

  final List<FeatureStatusEntity> statuses;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(GDRadius.tile),
      ),
      child: Column(
        children: [
          for (final (index, status) in statuses.indexed) ...[
            if (index > 0) Divider(color: colors.line, height: 1.0, thickness: 1.0),
            _ModuleRow(status: status),
          ],
        ],
      ),
    );
  }
}

final class _ModuleRow extends StatelessWidget {
  const _ModuleRow({required this.status});

  final FeatureStatusEntity status;

  static const double _blockedOpacity = 0.55;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final strings = context.gdStrings;
    final textStyles = context.gdTextStyles;
    final blockedBy = status.blockedBy;
    final missingPermission = status.missingPermission;
    final row = MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: GDSpacing.l, vertical: GDSpacing.xs),
        child: Row(
          spacing: GDSpacing.m,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(status.module.title.call(strings), style: textStyles.body.copyWith(fontWeight: FontWeight.w500)),
                  if (blockedBy != null)
                    Text(
                      strings.settingsModuleBlockedLabel(blockedBy.title.call(strings)),
                      style: textStyles.label.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w400),
                    )
                  else if (missingPermission != null)
                    Text(
                      strings.settingsModuleNeedsPermissionLabel(missingPermission.label.call(strings)),
                      style: textStyles.label.copyWith(color: colors.warn, fontWeight: FontWeight.w400),
                    ),
                ],
              ),
            ),
            if (blockedBy == null && missingPermission != null)
              OutlinedButton(
                onPressed: () => context.read<SettingsModulesBloc>().add(SettingsModuleToggleEvent(status.module, isEnabled: true)),
                child: Text(strings.settingsModuleGrantAction),
              ),
            // The user's own choice, as for a blocked module: the hint and grant button say why it is not running.
            Switch(
              value: status.isEnabled,
              onChanged: blockedBy == null ? (value) => context.read<SettingsModulesBloc>().add(SettingsModuleToggleEvent(status.module, isEnabled: value)) : null,
            ),
          ],
        ),
      ),
    );

    return blockedBy == null ? row : Opacity(opacity: _blockedOpacity, child: row);
  }
}

enum _SettingsSection { modules, display, reminders, weather, battery }
