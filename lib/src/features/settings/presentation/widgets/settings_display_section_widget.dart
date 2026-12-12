import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/locale/domain/entities/locale_preference_enum.dart';
import '../../../../shared/locale/presentation/blocs/app_locale_bloc.dart';
import 'settings_segments_widget.dart';

// Reads and changes the app-wide AppLocaleBloc provided above MaterialApp.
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
          // Half the width, as one column of the two-column Display grid in the design.
          const FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: 0.5, child: _LanguageField()),
        ],
      ),
    );
  }
}

final class _LanguageField extends StatelessWidget {
  const _LanguageField();

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: GDSpacing.s,
      children: [
        Text(strings.settingsLanguageLabel, style: context.gdTextStyles.label.copyWith(color: context.gdColors.textSecondary)),
        BlocSelector<AppLocaleBloc, AppLocaleState, LocalePreference>(
          selector: (state) => state.preference,
          builder: (_, selected) => _LanguageSegments(selected: selected),
        ),
      ],
    );
  }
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
