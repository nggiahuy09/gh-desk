import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../base/routes/router.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../domain/entities/weather_city_entity.dart';
import '../blocs/city_search/city_search_bloc.dart';

// Search at the top so the system keyboard never covers it: the field, then the place chips, then one line of status.
final class CitySearchView extends StatefulWidget {
  const CitySearchView({super.key});

  @override
  State<CitySearchView> createState() => _CitySearchViewState();
}

final class _CitySearchViewState extends State<CitySearchView> {
  final _controller = TextEditingController();

  // Opened directly it has nothing to pop, so it goes to Settings.
  void _onBack() => context.canPop() ? context.pop() : context.go(GDRoutes.settings);

  void _onClear() {
    _controller.clear();
    _onQueryChanged('');
  }

  void _onQueryChanged(String query) {
    setState(() {});
    context.read<CitySearchBloc>().add(CitySearchQueryChangeEvent(languageCode: Localizations.localeOf(context).languageCode, query: query));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return MultiBlocListener(
      listeners: [
        BlocListener<CitySearchBloc, CitySearchState>(listenWhen: (_, next) => next is CitySearchSavedState, listener: (_, _) => _onBack()),
        BlocListener<CitySearchBloc, CitySearchState>(
          listenWhen: (_, next) => next is CitySearchSaveErrorState,
          listener: (context, _) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(strings.citySearchSaveError))),
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(GDSpacing.l, GDSpacing.m, GDSpacing.l, 0.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: GDSpacing.m,
              children: [
                Row(
                  spacing: GDSpacing.s,
                  children: [
                    IconButton(onPressed: _onBack, tooltip: strings.citySearchBackAction, icon: const Icon(RemixIcons.arrow_left_s_line)),
                    Expanded(
                      child: _SearchField(controller: _controller, onChanged: _onQueryChanged),
                    ),
                    // Kept in the layout while empty, so the field does not jump when the first letter is typed.
                    Visibility.maintain(
                      visible: _controller.text.isNotEmpty,
                      child: IconButton(onPressed: _onClear, tooltip: strings.citySearchClearAction, icon: const Icon(RemixIcons.close_line)),
                    ),
                  ],
                ),
                // Chips and status line up with the field, past the back button.
                const Padding(
                  padding: EdgeInsets.only(left: kMinInteractiveDimension + GDSpacing.s),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: GDSpacing.m, children: [_PlaceChips(), _StatusLine()]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final void Function(String) onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(GDRadius.control),
      borderSide: BorderSide(color: colors.text, width: 1.5),
    );

    return TextField(
      controller: controller,
      autofocus: true,
      textInputAction: TextInputAction.search,
      style: context.gdTextStyles.body,
      decoration: InputDecoration(
        hintText: context.gdStrings.citySearchFieldLabel,
        prefixIcon: Icon(RemixIcons.search_line, color: colors.textSecondary),
        filled: true,
        fillColor: colors.surface,
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
      onChanged: onChanged,
    );
  }
}

// Use my location first, then the matches, in one row that scrolls sideways.
final class _PlaceChips extends StatelessWidget {
  const _PlaceChips();

  static const double _height = 40.0;

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return SizedBox(
      height: _height,
      child: BlocSelector<CitySearchBloc, CitySearchState, List<WeatherCityEntity>>(
        selector: (state) => state.results,
        builder: (_, results) => ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _PlaceChip(
              icon: RemixIcons.map_pin_line,
              label: strings.citySearchUseDeviceLocationAction,
              isPrimary: true,
              onTap: () => context.read<CitySearchBloc>().add(const CitySearchDeviceLocationPickEvent()),
            ),
            for (final city in results)
              Padding(
                padding: const EdgeInsets.only(left: GDSpacing.s),
                child: _PlaceChip(
                  label: city.name,
                  secondary: city.region,
                  onTap: () => context.read<CitySearchBloc>().add(CitySearchCityPickEvent(city)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final class _PlaceChip extends StatelessWidget {
  const _PlaceChip({required this.label, required this.onTap, this.icon, this.secondary, this.isPrimary = false});

  final IconData? icon;
  final String label;
  // The province or country, in the secondary text colour after a dot.
  final String? secondary;
  final bool isPrimary;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final textStyles = context.gdTextStyles;
    final foreground = isPrimary ? colors.background : colors.text;
    final borderRadius = BorderRadius.circular(GDRadius.pill);
    final secondary = this.secondary;
    final icon = this.icon;

    return Material(
      color: isPrimary ? colors.text : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(color: isPrimary ? colors.text : colors.line),
      ),
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GDSpacing.l),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: GDSpacing.s,
            children: [
              if (icon != null) Icon(icon, color: foreground, size: GDSpacing.l),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: label),
                    if (secondary != null)
                      TextSpan(
                        text: ' · $secondary',
                        style: TextStyle(color: colors.textSecondary, fontWeight: FontWeight.w400),
                      ),
                  ],
                ),
                maxLines: 1,
                style: textStyles.label.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// What to do next, or why nothing shows.
final class _StatusLine extends StatelessWidget {
  const _StatusLine();

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final strings = context.gdStrings;

    return BlocBuilder<CitySearchBloc, CitySearchState>(
      builder: (_, state) {
        final (text, color) = switch (state) {
          CitySearchIdleState() => (strings.citySearchTypeHint, colors.textSecondary),
          CitySearchResultsState(:final results) when results.isEmpty => (strings.citySearchNoResults, colors.textSecondary),
          CitySearchErrorState(:final isOffline) => (isOffline ? strings.citySearchOfflineError : strings.citySearchUnavailableError, colors.error),
          CitySearchLoadingState() ||
          CitySearchResultsState() ||
          CitySearchSavingState() ||
          CitySearchSavedState() ||
          CitySearchSaveErrorState() => (strings.citySearchSourceHint, colors.textSecondary),
        };
        return Text(
          text,
          style: context.gdTextStyles.label.copyWith(color: color, fontWeight: FontWeight.w400),
        );
      },
    );
  }
}
