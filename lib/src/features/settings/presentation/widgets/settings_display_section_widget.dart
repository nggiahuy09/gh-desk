import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/locale/domain/entities/locale_preference_enum.dart';
import '../../../../shared/locale/presentation/blocs/app_locale_bloc.dart';
import '../../../launcher/presentation/blocs/launcher_bloc.dart';
import 'settings_segments_widget.dart';

// The phone's Home button on the left, the language on the right; the language is the app-wide AppLocaleBloc provided above MaterialApp.
final class SettingsDisplaySectionWidget extends StatelessWidget {
  const SettingsDisplaySectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return BlocListener<AppLocaleBloc, AppLocaleState>(
      listenWhen: (_, next) => next is AppLocaleChangeErrorState,
      listener: (context, _) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.settingsLanguageSaveError))),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(GDSpacing.xl, GDSpacing.l, GDSpacing.xl, GDSpacing.xl),
        children: [
          Text(strings.settingsDisplayTitle, style: context.gdTextStyles.value),
          const SizedBox(height: GDSpacing.m),
          // Only Android has a launcher to choose; elsewhere the language keeps its column's width.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: GDSpacing.l,
            children: defaultTargetPlatform == TargetPlatform.android
                ? const [Expanded(child: _HomeButtonField()), Expanded(child: _LanguageField())]
                : const [Expanded(child: _LanguageField()), Spacer()],
          ),
        ],
      ),
    );
  }
}

// Says what the phone's Home button opens; a tap opens Android's page for choosing it.
final class _HomeButtonField extends StatefulWidget {
  const _HomeButtonField();

  @override
  State<_HomeButtonField> createState() => _HomeButtonFieldState();
}

final class _HomeButtonFieldState extends State<_HomeButtonField> {
  late final AppLifecycleListener _lifecycle;

  // The user chooses the launcher in system Settings, so it is checked again on the way back.
  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    _check();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _check() => context.read<LauncherBloc>().add(const LauncherCheckEvent());

  void _onSettingsError(BuildContext context, LauncherState state) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(context.gdStrings.settingsHomeButtonOpenError)));

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final strings = context.gdStrings;
    final textStyles = context.gdTextStyles;
    final borderRadius = BorderRadius.circular(GDRadius.tile);

    return _LabelledField(
      label: strings.settingsAlwaysOnLabel,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: colors.line),
        ),
        child: InkWell(
          borderRadius: borderRadius,
          onTap: () => context.read<LauncherBloc>().add(const LauncherSettingsOpenEvent()),
          child: Padding(
            padding: const EdgeInsets.all(GDSpacing.m),
            child: Row(
              spacing: GDSpacing.s,
              children: [
                Text(strings.settingsHomeButtonLabel, style: textStyles.body),
                Expanded(
                  child: BlocConsumer<LauncherBloc, LauncherState>(
                    listenWhen: (_, next) => next is LauncherSettingsErrorState,
                    listener: _onSettingsError,
                    builder: (_, state) => Text(
                      switch (state.isDefault) {
                        true => strings.settingsHomeButtonOwnLabel,
                        false => strings.settingsHomeButtonOtherLabel,
                        null => '',
                      },
                      style: textStyles.label.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w400),
                      textAlign: TextAlign.end,
                    ),
                  ),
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

final class _LanguageField extends StatelessWidget {
  const _LanguageField();

  @override
  Widget build(BuildContext context) => _LabelledField(
    label: context.gdStrings.settingsLanguageLabel,
    child: BlocSelector<AppLocaleBloc, AppLocaleState, LocalePreference>(
      selector: (state) => state.preference,
      builder: (_, selected) => _LanguageSegments(selected: selected),
    ),
  );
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

final class _LanguageSegments extends StatelessWidget {
  const _LanguageSegments({required this.selected});

  final LocalePreference selected;

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return SettingsSegmentsWidget(
      options: LocalePreference.values,
      selected: selected,
      onSelect: (preference) => context.read<AppLocaleBloc>().add(AppLocaleChangeEvent(preference)),
      labelOf: (preference) => switch (preference) {
        LocalePreference.system => strings.settingsLanguageSystemLabel,
        LocalePreference.english => strings.settingsLanguageEnglishLabel,
        LocalePreference.vietnamese => strings.settingsLanguageVietnameseLabel,
      },
    );
  }
}
