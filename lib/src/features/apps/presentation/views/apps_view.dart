import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../base/routes/router.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';
import '../../../../shared/widgets/gd_pill_button_widget.dart';
import '../../domain/entities/installed_app_entity.dart';
import '../blocs/apps_bloc.dart';

// The title on the left; every app of the phone on the right, in a grid that scrolls.
final class AppsView extends StatefulWidget {
  const AppsView({super.key});

  @override
  State<AppsView> createState() => _AppsViewState();
}

final class _AppsViewState extends State<AppsView> {
  late final AppLifecycleListener _lifecycle;

  // Canvas sizes, scaled with the screen.
  static const double _columnGap = 24.0;
  static const double _introWidth = 150.0;

  // Apps may have been installed or removed while GH Deck was hidden.
  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => context.read<AppsBloc>().add(const AppsRefreshEvent()));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onStateChanged(BuildContext context, AppsState state) {
    if (state is! AppsOpenErrorState) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.gdStrings.appsOpenError(state.appLabel))));
  }

  @override
  Widget build(BuildContext context) {
    final layout = context.gdLayout;
    final gap = layout.scaled(_columnGap);

    return BlocListener<AppsBloc, AppsState>(
      listener: _onStateChanged,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: gap),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                SizedBox(width: layout.scaled(_introWidth), child: const _AppsIntro()),
                VerticalDivider(color: context.gdColors.line, endIndent: gap, indent: gap, thickness: 1.0, width: 1.0),
                const Expanded(child: _AppsContent()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _AppsIntro extends StatelessWidget {
  const _AppsIntro();

  // Canvas size, scaled with the screen.
  static const double _titleFontSize = 32.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final strings = context.gdStrings;
    final textStyles = context.gdTextStyles;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: GDSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            // Opened directly it has nothing to pop.
            onPressed: () => context.canPop() ? context.pop() : context.go(GDRoutes.home),
            icon: const Icon(RemixIcons.arrow_left_s_line),
            label: Text(strings.appsBackAction),
            style: TextButton.styleFrom(alignment: Alignment.centerLeft, foregroundColor: colors.textSecondary, padding: EdgeInsets.zero, textStyle: textStyles.label),
          ),
          const SizedBox(height: GDSpacing.s),
          Text(strings.appsTitle, style: textStyles.display.copyWith(fontSize: context.gdLayout.scaled(_titleFontSize))),
          BlocSelector<AppsBloc, AppsState, int>(
            selector: (state) => state.apps.length,
            builder: (_, count) => count == 0
                ? const SizedBox.shrink()
                : Text(
                    strings.appsCount(count),
                    style: textStyles.label.copyWith(color: colors.textTertiary, fontWeight: FontWeight.w400),
                  ),
          ),
        ],
      ),
    );
  }
}

final class _AppsContent extends StatelessWidget {
  const _AppsContent();

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return BlocBuilder<AppsBloc, AppsState>(
      // An icon arriving rebuilds only its own cell.
      buildWhen: (prev, next) => prev.runtimeType != next.runtimeType || !listEquals(prev.apps, next.apps),
      builder: (_, state) => switch (state) {
        AppsLoadingState() => _AppsMessage(text: strings.appsLoading),
        AppsLoadErrorState() => _AppsMessage(
          action: GDPillButtonWidget(label: strings.appsRetryAction, onPressed: () => context.read<AppsBloc>().add(const AppsRefreshEvent())),
          text: strings.appsLoadError,
        ),
        AppsLoadedState(:final apps) || AppsOpenErrorState(:final apps) => apps.isEmpty ? _AppsMessage(text: strings.appsEmptyBody) : _AppsGrid(apps: apps),
      },
    );
  }
}

final class _AppsMessage extends StatelessWidget {
  const _AppsMessage({required this.text, this.action});

  final Widget? action;
  final String text;

  // Scaled with the screen.
  static const double _actionWidth = 160.0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: GDSpacing.l,
    children: [
      Text(
        text,
        style: context.gdTextStyles.body.copyWith(color: context.gdColors.textSecondary),
        textAlign: TextAlign.center,
      ),
      if (action != null) SizedBox(width: context.gdLayout.scaled(_actionWidth), child: action),
    ],
  );
}

final class _AppsGrid extends StatelessWidget {
  const _AppsGrid({required this.apps});

  final List<InstalledAppEntity> apps;

  // Canvas sizes, scaled with the screen: five columns on the design screen, more on a wider one.
  static const double _maxCellWidth = 112.0;
  static const double _verticalPadding = 20.0;

  @override
  Widget build(BuildContext context) {
    final layout = context.gdLayout;
    final labelStyle = context.gdTextStyles.label;
    // One line of label, at the text size chosen in the phone settings.
    final labelHeight = MediaQuery.textScalerOf(context).scale(labelStyle.fontSize!) * labelStyle.height!;

    return GridView.builder(
      padding: EdgeInsets.symmetric(vertical: layout.scaled(_verticalPadding)),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        crossAxisSpacing: GDSpacing.s,
        mainAxisExtent: (layout.scaled(_AppCell.iconSize) + labelHeight + _AppCell.gap + _AppCell.verticalPadding * 2).ceilToDouble(),
        mainAxisSpacing: GDSpacing.m,
        maxCrossAxisExtent: layout.scaled(_maxCellWidth),
      ),
      itemBuilder: (_, index) => _AppCell(key: ValueKey(apps[index]), app: apps[index]),
      itemCount: apps.length,
    );
  }
}

// Asks for its icon when it scrolls into view.
final class _AppCell extends StatefulWidget {
  const _AppCell({required this.app, super.key});

  final InstalledAppEntity app;

  static const double gap = GDSpacing.s;
  // Canvas size, scaled with the screen.
  static const double iconSize = 48.0;
  static const double verticalPadding = GDSpacing.s;

  @override
  State<_AppCell> createState() => _AppCellState();
}

final class _AppCellState extends State<_AppCell> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sizePx = (context.gdLayout.scaled(_AppCell.iconSize) * MediaQuery.devicePixelRatioOf(context)).round();
    context.read<AppsBloc>().add(AppsIconLoadEvent(widget.app, sizePx));
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(GDRadius.tile),
      onTap: () => context.read<AppsBloc>().add(AppsOpenEvent(widget.app)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: GDSpacing.xs, vertical: _AppCell.verticalPadding),
        child: Column(
          spacing: _AppCell.gap,
          children: [
            SizedBox.square(
              dimension: context.gdLayout.scaled(_AppCell.iconSize),
              child: BlocSelector<AppsBloc, AppsState, Uint8List?>(
                selector: (state) => state.icons[widget.app],
                builder: (_, icon) => icon == null ? const _IconPlaceholder() : Image.memory(icon, excludeFromSemantics: true, gaplessPlayback: true),
              ),
            ),
            Text(
              widget.app.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.gdTextStyles.label.copyWith(color: context.gdColors.textSecondary, fontWeight: FontWeight.w400),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}

final class _IconPlaceholder extends StatelessWidget {
  const _IconPlaceholder();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: context.gdColors.fill, borderRadius: BorderRadius.circular(GDRadius.tile)),
  );
}
