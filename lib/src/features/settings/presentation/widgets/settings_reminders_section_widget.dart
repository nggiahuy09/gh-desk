import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../l10n/gd_formatters.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';
import '../../../reminders/domain/entities/reminder_active_hours.dart';
import '../../../reminders/domain/entities/reminder_entity.dart';
import '../../../reminders/domain/entities/reminder_rule.dart';
import '../../../reminders/presentation/blocs/reminder_settings/reminder_settings_bloc.dart';
import '../../../water/domain/entities/water_preferences_entity.dart';
import '../../../water/presentation/blocs/water_bloc.dart';
import 'settings_segments_widget.dart';

// Settings › Reminders: the reminders on the left, the picked one's switch and schedule on the right.
final class SettingsRemindersSectionWidget extends StatefulWidget {
  const SettingsRemindersSectionWidget({super.key});

  @override
  State<SettingsRemindersSectionWidget> createState() => _SettingsRemindersSectionWidgetState();
}

final class _SettingsRemindersSectionWidgetState extends State<SettingsRemindersSectionWidget> {
  // Canvas width of the list, scaled with the screen.
  static const double _listWidth = 210.0;

  // Null until one is picked: the first shows.
  int? _selectedId;

  void _onSelect(int id) => setState(() => _selectedId = id);

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;
    final textStyles = context.gdTextStyles;

    return BlocConsumer<ReminderSettingsBloc, ReminderSettingsState>(
      listenWhen: (_, next) => next is ReminderSettingsSaveErrorState,
      listener: (context, _) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.settingsRemindersSaveError))),
      buildWhen: (_, next) => next is! ReminderSettingsSaveErrorState,
      builder: (_, state) {
        final reminders = state.reminders;
        final selected = reminders.where((reminder) => reminder.id == _selectedId).firstOrNull ?? reminders.firstOrNull;

        return ListView(
          padding: const EdgeInsets.fromLTRB(GDSpacing.xl, GDSpacing.l, GDSpacing.xl, GDSpacing.xl),
          children: [
            Text(strings.settingsRemindersTitle, style: textStyles.value),
            ...switch (state) {
              ReminderSettingsLoadErrorState() => [
                Text(
                  strings.settingsRemindersLoadError,
                  style: textStyles.label.copyWith(color: context.gdColors.error, fontWeight: FontWeight.w400),
                ),
              ],
              ReminderSettingsLoadingState() || ReminderSettingsLoadedState() || ReminderSettingsSaveErrorState() => const <Widget>[],
            },
            const SizedBox(height: GDSpacing.m),
            if (selected != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: GDSpacing.l,
                children: [
                  SizedBox(
                    width: context.gdLayout.scaled(_listWidth),
                    child: _Panel(
                      children: [
                        for (final reminder in reminders) _ReminderItem(reminder: reminder, isSelected: reminder == selected, onTap: () => _onSelect(reminder.id)),
                      ],
                    ),
                  ),
                  Expanded(child: _ReminderDetail(reminder: selected)),
                ],
              ),
          ],
        );
      },
    );
  }
}

// Rows on a bordered surface, split by hairlines.
final class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;

    return Material(
      clipBehavior: Clip.antiAlias,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GDRadius.tile),
        side: BorderSide(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) Divider(color: colors.line, height: 1.0, thickness: 1.0),
            child,
          ],
        ],
      ),
    );
  }
}

// A reminder's name and when it comes; a dot marks the ones switched on.
final class _ReminderItem extends StatelessWidget {
  const _ReminderItem({required this.reminder, required this.isSelected, required this.onTap});

  final ReminderEntity reminder;
  final bool isSelected;
  final void Function() onTap;

  static const double _dotSize = 6.0;
  static const double _minHeight = 48.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final strings = context.gdStrings;
    final textStyles = context.gdTextStyles;
    final isEnabled = reminder.isEnabled;

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          color: isSelected ? colors.fill : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: GDSpacing.m, vertical: GDSpacing.xs),
              child: Row(
                spacing: GDSpacing.s,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _nameOf(reminder, strings),
                          style: textStyles.label.copyWith(color: isEnabled ? colors.text : colors.textSecondary),
                        ),
                        Text(
                          switch (reminder.rule) {
                            _ when !isEnabled => strings.settingsRemindersOffSummary,
                            IntervalReminderRule(:final intervalMinutes) => strings.settingsRemindersIntervalSummary(intervalMinutes),
                            DailyReminderRule(:final minuteOfDay) => strings.settingsRemindersDailySummary(_timeOf(context, minuteOfDay)),
                          },
                          style: textStyles.label.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                  if (isEnabled)
                    DecoratedBox(
                      decoration: BoxDecoration(color: colors.text, shape: BoxShape.circle),
                      child: const SizedBox.square(dimension: _dotSize),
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

final class _ReminderDetail extends StatelessWidget {
  const _ReminderDetail({required this.reminder});

  final ReminderEntity reminder;

  static const _intervals = [10, 15, 20, 30, 45, 60, 90, 120, 180, 240];

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;
    final id = reminder.id;

    return _Panel(
      children: [
        MergeSemantics(
          child: _DetailRow(
            label: _nameOf(reminder, strings),
            children: [
              Switch(
                value: reminder.isEnabled,
                onChanged: (value) => context.read<ReminderSettingsBloc>().add(ReminderSettingsToggleEvent(id, isEnabled: value)),
              ),
            ],
          ),
        ),
        if (reminder.type == ReminderType.water) const _WaterRows(),
        ...switch (reminder.rule) {
          IntervalReminderRule(:final intervalMinutes) => [
            _DetailRow(
              label: strings.settingsRemindersIntervalLabel,
              children: [
                _MenuChip(
                  options: _intervals,
                  selected: intervalMinutes,
                  semanticsLabel: strings.settingsRemindersIntervalLabel,
                  onSelect: (minutes) => context.read<ReminderSettingsBloc>().add(ReminderSettingsIntervalEvent(id: id, minutes: minutes)),
                  labelOf: strings.settingsRemindersIntervalOption,
                ),
              ],
            ),
            _ActiveHoursRow(hours: reminder.activeHours, id: id),
          ],
          // A fixed time of day needs no active hours.
          DailyReminderRule(:final minuteOfDay) => [
            _DetailRow(
              label: strings.settingsRemindersDailyTimeLabel,
              children: [
                _TimeChip(
                  minuteOfDay: minuteOfDay,
                  semanticsLabel: strings.settingsRemindersDailyTimeLabel,
                  onSelect: (minute) => context.read<ReminderSettingsBloc>().add(ReminderSettingsDailyTimeEvent(id: id, minuteOfDay: minute)),
                ),
              ],
            ),
          ],
        },
      ],
    );
  }
}

// The daily goal and the glass size, also used by the water tile and cards. Locked until they are read.
final class _WaterRows extends StatelessWidget {
  const _WaterRows();

  // Canvas width of the three glass sizes, scaled with the screen.
  static const double _segmentsWidth = 180.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final strings = context.gdStrings;

    return BlocConsumer<WaterBloc, WaterState>(
      listenWhen: (_, next) => next is WaterSaveErrorState,
      listener: (context, _) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.settingsRemindersWaterSaveError))),
      buildWhen: (previous, next) => previous.intake?.preferences != next.intake?.preferences,
      builder: (_, state) {
        final preferences = state.intake?.preferences;
        final goalMl = preferences?.goalMl;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DetailRow(
              label: strings.settingsRemindersGoalLabel,
              children: [
                _StepButton(
                  icon: RemixIcons.subtract_line,
                  tooltip: strings.settingsRemindersGoalDecreaseAction,
                  onPressed: goalMl == null || goalMl <= WaterPreferencesEntity.minGoalMl
                      ? null
                      : () => context.read<WaterBloc>().add(const WaterGoalChangeEvent(-WaterPreferencesEntity.goalStepMl)),
                ),
                Text(
                  goalMl == null ? strings.settingsRemindersGoalPlaceholder : strings.settingsRemindersGoalValue(context.gdFormats.decimal(goalMl / 1000.0, 1)),
                  style: context.gdTextStyles.title,
                ),
                _StepButton(
                  icon: RemixIcons.add_line,
                  tooltip: strings.settingsRemindersGoalIncreaseAction,
                  onPressed: goalMl == null || goalMl >= WaterPreferencesEntity.maxGoalMl
                      ? null
                      : () => context.read<WaterBloc>().add(const WaterGoalChangeEvent(WaterPreferencesEntity.goalStepMl)),
                ),
              ],
            ),
            Divider(color: colors.line, height: 1.0, thickness: 1.0),
            _DetailRow(
              label: strings.settingsRemindersGlassLabel,
              children: [
                SizedBox(
                  width: context.gdLayout.scaled(_segmentsWidth),
                  child: IgnorePointer(
                    ignoring: preferences == null,
                    child: SettingsSegmentsWidget<WaterGlassSize?>(
                      options: WaterGlassSize.values,
                      selected: preferences?.glassSize,
                      onSelect: (size) {
                        if (size != null) context.read<WaterBloc>().add(WaterGlassSizeChangeEvent(size));
                      },
                      labelOf: (size) => strings.settingsRemindersGlassOption(size?.ml ?? 0),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

final class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.tooltip, this.onPressed});

  final IconData icon;
  final String tooltip;
  final void Function()? onPressed;

  static const double _size = 40.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;

    return IconButton.outlined(
      constraints: const BoxConstraints.tightFor(height: _size, width: _size),
      iconSize: GDSpacing.l,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        foregroundColor: colors.text,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(GDRadius.control)),
        side: BorderSide(color: colors.line),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      tooltip: tooltip,
      icon: Icon(icon),
    );
  }
}

// The switch turns the limit on and off; off means all day.
final class _ActiveHoursRow extends StatelessWidget {
  const _ActiveHoursRow({required this.hours, required this.id});

  final ReminderActiveHours? hours;
  final int id;

  void _onChange(BuildContext context, int fromMinute, int toMinute) =>
      context.read<ReminderSettingsBloc>().add(ReminderSettingsActiveHoursEvent(id: id, fromMinute: fromMinute, toMinute: toMinute));

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final strings = context.gdStrings;
    final hours = this.hours;

    return _DetailRow(
      label: strings.settingsRemindersActiveHoursLabel,
      children: [
        // Each side leaves out the other's time: a window that opens and closes at once is not allowed.
        if (hours == null)
          Text(
            strings.settingsRemindersAllDayLabel,
            style: context.gdTextStyles.label.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w400),
          )
        else ...[
          _TimeChip(
            minuteOfDay: hours.fromMinute,
            excludedMinute: hours.toMinute,
            semanticsLabel: strings.settingsRemindersFromLabel,
            onSelect: (minute) => _onChange(context, minute, hours.toMinute),
          ),
          Icon(RemixIcons.arrow_right_line, color: colors.textSecondary, size: GDSpacing.m),
          _TimeChip(
            minuteOfDay: hours.toMinute,
            excludedMinute: hours.fromMinute,
            semanticsLabel: strings.settingsRemindersToLabel,
            onSelect: (minute) => _onChange(context, hours.fromMinute, minute),
          ),
        ],
        Semantics(
          label: strings.settingsRemindersActiveHoursLabel,
          child: Switch(
            value: hours != null,
            onChanged: (value) => value
                ? _onChange(context, ReminderActiveHours.defaultFromMinute, ReminderActiveHours.defaultToMinute)
                : context.read<ReminderSettingsBloc>().add(ReminderSettingsAllDayEvent(id)),
          ),
        ),
      ],
    );
  }
}

// A label with its controls at the end; they move to a line of their own when the row is too narrow.
final class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.children, required this.label});

  final List<Widget> children;
  final String label;

  static const double _minHeight = 48.0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: _minHeight),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: GDSpacing.m, vertical: GDSpacing.xs),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runAlignment: WrapAlignment.center,
        spacing: GDSpacing.m,
        children: [
          Text(label, style: context.gdTextStyles.body),
          Row(mainAxisSize: MainAxisSize.min, spacing: GDSpacing.s, children: children),
        ],
      ),
    ),
  );
}

// Times of day a quarter of an hour apart.
final class _TimeChip extends StatelessWidget {
  const _TimeChip({required this.semanticsLabel, required this.minuteOfDay, required this.onSelect, this.excludedMinute});

  final String semanticsLabel;
  final int minuteOfDay;
  final int? excludedMinute;
  final void Function(int minuteOfDay) onSelect;

  static const int _step = 15;

  @override
  Widget build(BuildContext context) => _MenuChip(
    options: [
      for (var minute = 0; minute < Duration.minutesPerDay; minute += _step)
        if (minute != excludedMinute) minute,
    ],
    selected: minuteOfDay,
    semanticsLabel: semanticsLabel,
    onSelect: onSelect,
    labelOf: (minute) => _timeOf(context, minute),
  );
}

// The current value on a chip that opens a menu of choices; a value that is not one of them is listed in its place.
final class _MenuChip extends StatelessWidget {
  const _MenuChip({required this.options, required this.selected, required this.semanticsLabel, required this.onSelect, required this.labelOf});

  final List<int> options;
  final int selected;
  final String semanticsLabel;
  final void Function(int option) onSelect;
  final String Function(int option) labelOf;

  // Keeps the menu on small screens, where it scrolls.
  static const double _menuMaxHeight = 240.0;
  static const double _minHeight = 40.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final style = context.gdTextStyles.label;

    return PopupMenuButton<int>(
      color: colors.surface,
      constraints: const BoxConstraints(maxHeight: _menuMaxHeight),
      initialValue: selected,
      onSelected: (option) {
        if (option != selected) onSelect.call(option);
      },
      tooltip: semanticsLabel,
      itemBuilder: (_) => [
        for (final option in {...options, selected}.toList()..sort())
          PopupMenuItem(
            value: option,
            height: _minHeight,
            child: Text(labelOf.call(option), style: style),
          ),
      ],
      child: SizedBox(
        height: _minHeight,
        child: Center(
          widthFactor: 1.0,
          child: DecoratedBox(
            decoration: BoxDecoration(color: colors.fill, borderRadius: BorderRadius.circular(GDRadius.control)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: GDSpacing.s, vertical: GDSpacing.xs),
              child: Text(labelOf.call(selected), style: style),
            ),
          ),
        ),
      ),
    );
  }
}

String _nameOf(ReminderEntity reminder, GDLocalizations strings) => reminder.title ?? reminder.type.label?.call(strings) ?? '';

// The date is any day: only its time shows.
String _timeOf(BuildContext context, int minuteOfDay) => context.gdFormats.time(DateTime(2026, 1, 1, minuteOfDay ~/ 60, minuteOfDay % 60));
