import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../l10n/gd_formatters.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';
import '../../domain/entities/water_intake_entity.dart';
import '../../domain/entities/water_preferences_entity.dart';
import '../blocs/water_bloc.dart';

// Logs a glass of water: progress ring, one button per glass size, and undo. Laid out like the canvas's reminder card.
final class WaterCardWidget extends StatefulWidget {
  const WaterCardWidget({super.key});

  // The dialog sits above the page, so it is handed the page's bloc.
  static Future<void> show(BuildContext context) {
    final bloc = context.read<WaterBloc>();
    return showDialog<void>(
      context: context,
      barrierColor: context.gdColors.background.withValues(alpha: _barrierOpacity),
      builder: (_) => BlocProvider.value(value: bloc, child: const WaterCardWidget()),
    );
  }

  // The canvas shows Home behind the card at 22%.
  static const double _barrierOpacity = 0.78;

  @override
  State<WaterCardWidget> createState() => _WaterCardWidgetState();
}

final class _WaterCardWidgetState extends State<WaterCardWidget> {
  // Canvas sizes, scaled with the screen.
  static const double _gap = 16.0;
  static const double _horizontalPadding = 24.0;
  static const double _verticalPadding = 22.0;
  static const double _width = 480.0;

  // Until the next tap on a button.
  bool _hasSaveError = false;

  void _send(WaterEvent event) {
    setState(() => _hasSaveError = false);
    context.read<WaterBloc>().add(event);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final layout = context.gdLayout;
    final strings = context.gdStrings;

    return BlocListener<WaterBloc, WaterState>(
      listenWhen: (_, next) => next is WaterSaveErrorState,
      listener: (_, _) => setState(() => _hasSaveError = true),
      child: Dialog(
        backgroundColor: colors.surface,
        constraints: BoxConstraints(maxWidth: layout.scaled(_width)),
        elevation: 0.0,
        insetPadding: const EdgeInsets.all(GDSpacing.l),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GDRadius.sheet),
          side: BorderSide(color: colors.lineStrong),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: layout.scaled(_horizontalPadding), vertical: layout.scaled(_verticalPadding)),
          child: BlocBuilder<WaterBloc, WaterState>(
            buildWhen: (_, next) => next is! WaterSaveErrorState,
            builder: (_, state) {
              final intake = state.intake;
              final latestLog = intake?.latestLog;
              final glassSize = intake?.preferences.glassSize;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                spacing: layout.scaled(_gap),
                children: [
                  _Summary(
                    intake: intake,
                    error: switch (state) {
                      _ when _hasSaveError => strings.waterCardSaveError,
                      WaterLoadErrorState() => strings.waterCardUnavailableError,
                      WaterLoadingState() || WaterLoadedState() || WaterSaveErrorState() => null,
                    },
                  ),
                  Row(
                    spacing: GDSpacing.s,
                    children: [
                      for (final size in WaterGlassSize.values)
                        Expanded(
                          child: _PillButton(
                            label: strings.waterCardAddAction(size.ml),
                            isPrimary: size == glassSize,
                            onPressed: () => _send(WaterGlassAddEvent(size.ml)),
                          ),
                        ),
                    ],
                  ),
                  Divider(color: colors.line, height: 1.0, thickness: 1.0),
                  Row(
                    spacing: GDSpacing.s,
                    children: [
                      Expanded(
                        child: _PillButton(
                          label: latestLog == null ? strings.waterCardUndoEmptyAction : strings.waterCardUndoAction(latestLog.ml),
                          onPressed: latestLog == null ? null : () => _send(WaterGlassUndoEvent(latestLog.id)),
                        ),
                      ),
                      Expanded(
                        child: _PillButton(label: strings.waterCardCloseAction, onPressed: () => Navigator.of(context).pop()),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// The ring beside the title and today's amount; an error takes the amount's place.
final class _Summary extends StatelessWidget {
  const _Summary({required this.intake, this.error});

  final WaterIntakeEntity? intake;
  final String? error;

  // Canvas sizes, scaled with the screen.
  static const double _ringSize = 72.0;
  static const double _ringWidth = 5.0;
  static const double _titleFontSize = 26.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final formats = context.gdFormats;
    final layout = context.gdLayout;
    final strings = context.gdStrings;
    final textStyles = context.gdTextStyles;
    final error = this.error;
    final intake = this.intake;

    return Row(
      spacing: GDSpacing.l,
      children: [
        SizedBox.square(
          dimension: layout.scaled(_ringSize),
          child: Stack(
            alignment: Alignment.center,
            fit: StackFit.expand,
            children: [
              TweenAnimationBuilder<double>(
                curve: GDMotion.curve,
                duration: GDMotion.page,
                tween: Tween(end: intake?.progress ?? 0.0),
                builder: (_, progress, _) => CircularProgressIndicator(
                  backgroundColor: colors.line,
                  color: colors.text,
                  strokeAlign: BorderSide.strokeAlignInside,
                  strokeCap: StrokeCap.round,
                  strokeWidth: layout.scaled(_ringWidth),
                  value: progress,
                ),
              ),
              if (intake != null)
                Center(
                  // Rounded down, so 100% means the goal is reached.
                  child: Text(strings.waterCardPercentValue((intake.progress * 100.0).floor()), style: textStyles.label),
                ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: GDSpacing.xs,
            children: [
              Text(
                strings.waterCardTitle,
                style: textStyles.value.copyWith(fontSize: layout.scaled(_titleFontSize)),
              ),
              if (error != null)
                Text(error, style: textStyles.body.copyWith(color: colors.error))
              else if (intake != null)
                Text(
                  strings.waterCardSummary(
                    intake.glassGoal,
                    formats.decimal(intake.totalMl / 1000.0, 2),
                    formats.decimal(intake.preferences.goalMl / 1000.0, 1),
                    intake.glasses,
                  ),
                  style: textStyles.body.copyWith(color: colors.textSecondary),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, this.isPrimary = false, this.onPressed});

  final String label;
  final bool isPrimary;
  final void Function()? onPressed;

  // Never below the design system's 44 dp hit area on small screens.
  static const double _height = 44.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: isPrimary ? colors.text : null,
        disabledForegroundColor: colors.textTertiary,
        foregroundColor: isPrimary ? colors.background : colors.text,
        minimumSize: Size.fromHeight(math.max(context.gdLayout.scaled(_height), _height)),
        padding: const EdgeInsets.symmetric(horizontal: GDSpacing.s),
        shape: const StadiumBorder(),
        side: BorderSide(color: isPrimary ? colors.text : colors.lineStrong),
        textStyle: context.gdTextStyles.label,
      ),
      child: Text(label, maxLines: 1, softWrap: false),
    );
  }
}
