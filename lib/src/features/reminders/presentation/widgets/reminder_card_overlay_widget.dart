import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../l10n/gd_formatters.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';
import '../../../../shared/widgets/gd_pill_button_widget.dart';
import '../../../water/domain/entities/water_preferences_entity.dart';
import '../../../water/presentation/blocs/water_bloc.dart';
import '../../domain/entities/fired_reminder_entity.dart';
import '../../domain/entities/reminder_entity.dart';
import '../../domain/rules/reminder_schedule.dart';
import '../blocs/reminder_card/reminder_card_bloc.dart';

// Dims the lock screen and shows the fired reminder waiting for an answer; empty and untouchable while there is none.
final class ReminderCardOverlayWidget extends StatelessWidget {
  const ReminderCardOverlayWidget({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<ReminderCardBloc, ReminderCardState>(
    builder: (_, state) {
      final fired = state.fired;

      return AnimatedSwitcher(
        duration: GDMotion.page,
        switchInCurve: GDMotion.curve,
        child: fired == null
            ? const SizedBox.shrink()
            : _Overlay(
                key: ValueKey(fired.logId),
                fired: fired,
                hasSaveError: switch (state) {
                  ReminderCardSaveErrorState() => true,
                  ReminderCardHiddenState() || ReminderCardShownState() => false,
                },
              ),
      );
    },
  );
}

final class _Overlay extends StatelessWidget {
  const _Overlay({required this.fired, required this.hasSaveError, super.key});

  final FiredReminderEntity fired;
  final bool hasSaveError;

  // The canvas shows Home behind the card at 22%.
  static const double _barrierOpacity = 0.78;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;

    return Stack(
      children: [
        ModalBarrier(color: colors.background.withValues(alpha: _barrierOpacity), dismissible: false),
        SafeArea(
          child: Center(
            // Large system text can make the card taller than a small screen.
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(GDSpacing.l),
              child: _Card(fired: fired, hasSaveError: hasSaveError),
            ),
          ),
        ),
      ],
    );
  }
}

final class _Card extends StatelessWidget {
  const _Card({required this.fired, required this.hasSaveError});

  final FiredReminderEntity fired;
  final bool hasSaveError;

  // Canvas sizes, scaled with the screen.
  static const double _gap = 16.0;
  static const double _horizontalPadding = 24.0;
  static const double _verticalPadding = 22.0;
  static const double _width = 480.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final layout = context.gdLayout;
    final strings = context.gdStrings;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: layout.scaled(_width)),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GDRadius.sheet),
          side: BorderSide(color: colors.lineStrong),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: layout.scaled(_horizontalPadding), vertical: layout.scaled(_verticalPadding)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: layout.scaled(_gap),
            children: [
              if (fired.reminder.type == ReminderType.water)
                // Its own bloc, so the card does not depend on Home's.
                BlocProvider(
                  create: (_) => WaterBloc(),
                  child: _WaterBody(fired: fired, hasSaveError: hasSaveError),
                )
              else ...[
                _Header(fired: fired, hasSaveError: hasSaveError, body: fired.reminder.type.cardBody?.call(strings)),
                GDPillButtonWidget(
                  label: strings.reminderCardDoneAction,
                  isPrimary: true,
                  onPressed: () => context.read<ReminderCardBloc>().add(ReminderCardAnswerEvent(ReminderAnswer.done, fired.logId)),
                ),
              ],
              Divider(color: colors.line, height: 1.0, thickness: 1.0),
              Row(
                spacing: GDSpacing.s,
                children: [
                  Expanded(
                    child: GDPillButtonWidget(
                      label: strings.reminderCardSnoozeAction(ReminderSchedule.snoozeDuration.inMinutes),
                      isSecondary: true,
                      onPressed: () => context.read<ReminderCardBloc>().add(ReminderCardSnoozeEvent(fired.logId)),
                    ),
                  ),
                  Expanded(
                    child: GDPillButtonWidget(
                      label: strings.reminderCardSkipAction,
                      isSecondary: true,
                      onPressed: () => context.read<ReminderCardBloc>().add(ReminderCardAnswerEvent(ReminderAnswer.skipped, fired.logId)),
                    ),
                  ),
                ],
              ),
              // Drawn below the card on the canvas, where the real Home shows its battery row.
              Text(
                strings.reminderCardAutoDismissHint(FiredReminderEntity.answerWindow.inMinutes),
                style: context.gdTextStyles.label.copyWith(color: colors.textTertiary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Today's amount and one button per glass size, the chosen one filled. The buttons work even while the amount cannot be read.
final class _WaterBody extends StatelessWidget {
  const _WaterBody({required this.fired, required this.hasSaveError});

  final FiredReminderEntity fired;
  final bool hasSaveError;

  @override
  Widget build(BuildContext context) {
    final formats = context.gdFormats;
    final layout = context.gdLayout;
    final strings = context.gdStrings;

    return BlocBuilder<WaterBloc, WaterState>(
      builder: (_, state) {
        final intake = state.intake;
        final latestLog = intake?.latestLog;
        final amount = formats.decimal((intake?.totalMl ?? 0) / 1000.0, 2);
        final goal = formats.decimal((intake?.preferences.goalMl ?? 0) / 1000.0, 1);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: layout.scaled(_Card._gap),
          children: [
            _Header(
              fired: fired,
              hasSaveError: hasSaveError,
              body: switch (latestLog) {
                _ when intake == null => null,
                null => strings.reminderCardWaterSummary(amount, goal),
                _ => strings.reminderCardWaterLastGlassSummary(amount, goal, formats.duration(clock.now().difference(latestLog.at))),
              },
            ),
            Row(
              spacing: GDSpacing.s,
              children: [
                for (final size in WaterGlassSize.values)
                  Expanded(
                    child: GDPillButtonWidget(
                      label: strings.reminderCardWaterAddAction(size.ml),
                      isPrimary: size == intake?.preferences.glassSize,
                      onPressed: () => context.read<ReminderCardBloc>().add(ReminderCardWaterEvent(logId: fired.logId, ml: size.ml)),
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

// The reminder's icon, title and line of detail beside the time it fired; a save error takes the detail's place.
final class _Header extends StatelessWidget {
  const _Header({required this.fired, required this.hasSaveError, this.body});

  final FiredReminderEntity fired;
  final String? body;
  final bool hasSaveError;

  // Canvas sizes, scaled with the screen.
  static const double _circleSize = 48.0;
  static const double _iconSize = 22.0;
  static const double _titleFontSize = 26.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final layout = context.gdLayout;
    final strings = context.gdStrings;
    final textStyles = context.gdTextStyles;
    final reminder = fired.reminder;
    final body = hasSaveError ? strings.reminderCardSaveError : this.body;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: GDSpacing.l,
      children: [
        DecoratedBox(
          decoration: ShapeDecoration(
            shape: CircleBorder(side: BorderSide(color: colors.lineStrong)),
          ),
          child: SizedBox.square(
            dimension: layout.scaled(_circleSize),
            child: Icon(reminder.type.icon, color: colors.text, size: layout.scaled(_iconSize)),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: GDSpacing.xs,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  reminder.title ?? reminder.type.cardTitle?.call(strings) ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textStyles.value.copyWith(fontSize: layout.scaled(_titleFontSize)),
                ),
              ),
              if (body != null) Text(body, style: textStyles.body.copyWith(color: hasSaveError ? colors.error : colors.textSecondary)),
            ],
          ),
        ),
        Text(context.gdFormats.time(fired.firedAt.toLocal()), style: textStyles.mono.copyWith(color: colors.textTertiary)),
      ],
    );
  }
}
