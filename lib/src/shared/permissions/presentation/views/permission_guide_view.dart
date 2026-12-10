import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../base/routes/router.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../helpers/layout/gd_layout.dart';
import '../../domain/entities/permission_kind_enum.dart';
import '../../domain/entities/permission_status_enum.dart';
import '../blocs/permission_guide_bloc.dart';

final class PermissionGuideView extends StatelessWidget {
  const PermissionGuideView({required this.permission, super.key});

  final PermissionKind permission;

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return MultiBlocListener(
      listeners: [
        BlocListener<PermissionGuideBloc, PermissionGuideState>(
          listenWhen: (_, next) => next is PermissionGuideGrantedState,
          listener: (context, _) => _close(context, isGranted: true),
        ),
        BlocListener<PermissionGuideBloc, PermissionGuideState>(
          listenWhen: (_, next) => next is PermissionGuideActionErrorState,
          listener: (context, _) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(strings.permissionGuideActionError))),
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: GDSpacing.xl, vertical: GDSpacing.l),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: GDSpacing.xl,
              children: [
                SizedBox(
                  width: context.gdLayout.scaled(270.0),
                  child: _GuideIntro(permission: permission),
                ),
                Expanded(child: _GuideSteps(permission: permission)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Opened from another screen it pops with the result; opened directly it has nothing to pop.
void _close(BuildContext context, {required bool isGranted}) => context.canPop() ? context.pop(isGranted) : context.go(GDRoutes.home);

final class _GuideIntro extends StatelessWidget {
  const _GuideIntro({required this.permission});

  final PermissionKind permission;

  static const double _iconBoxSize = 44.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final strings = context.gdStrings;
    final textStyles = context.gdTextStyles;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: GDSpacing.m,
        children: [
          TextButton.icon(
            onPressed: () => _close(context, isGranted: false),
            icon: const Icon(RemixIcons.arrow_left_s_line),
            label: Text(strings.permissionGuideBackAction),
            style: TextButton.styleFrom(foregroundColor: colors.textSecondary, padding: EdgeInsets.zero, textStyle: textStyles.label),
          ),
          SizedBox.square(
            dimension: _iconBoxSize,
            child: DecoratedBox(
              decoration: BoxDecoration(color: colors.text, borderRadius: BorderRadius.circular(GDRadius.control)),
              child: Icon(RemixIcons.lock_unlock_line, color: colors.background),
            ),
          ),
          Text(permission.title.call(strings), style: textStyles.value),
          Text(permission.body.call(strings), style: textStyles.body.copyWith(color: colors.textSecondary)),
          BlocSelector<PermissionGuideBloc, PermissionGuideState, PermissionStatus?>(
            selector: (state) => state.status,
            builder: (_, status) => switch (status) {
              null || PermissionStatus.granted => const SizedBox.shrink(),
              PermissionStatus.unavailable => _StatusNote(text: strings.permissionGuideUnavailableNote),
              PermissionStatus.denied || PermissionStatus.blocked => _StatusNote(text: strings.permissionGuideNotGrantedNote),
            },
          ),
        ],
      ),
    );
  }
}

final class _StatusNote extends StatelessWidget {
  const _StatusNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(GDRadius.control),
      ),
      child: Padding(
        padding: const EdgeInsets.all(GDSpacing.m),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: GDSpacing.s,
          children: [
            Icon(RemixIcons.error_warning_line, color: colors.error, size: GDSpacing.l),
            Expanded(
              child: Text(text, style: context.gdTextStyles.label.copyWith(fontWeight: FontWeight.w400)),
            ),
          ],
        ),
      ),
    );
  }
}

final class _GuideSteps extends StatelessWidget {
  const _GuideSteps({required this.permission});

  final PermissionKind permission;

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: GDSpacing.m,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: BlocBuilder<PermissionGuideBloc, PermissionGuideState>(
              builder: (_, state) => switch (state) {
                PermissionGuideLoadingState() || PermissionGuideGrantedState() => const SizedBox.shrink(),
                PermissionGuideLoadErrorState() => Text(
                  strings.permissionGuideLoadError,
                  style: context.gdTextStyles.body.copyWith(color: context.gdColors.textSecondary),
                ),
                PermissionGuideLoadedState(:final status) || PermissionGuideActionErrorState(:final status) => _StepList(permission: permission, status: status),
              },
            ),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: GDSpacing.s,
          runSpacing: GDSpacing.s,
          children: [
            OutlinedButton(onPressed: () => _close(context, isGranted: false), child: Text(strings.permissionGuideNotNowAction)),
            FilledButton(
              onPressed: () => context.read<PermissionGuideBloc>().add(const PermissionGuideCheckAgainEvent()),
              child: Text(strings.permissionGuideCheckAgainAction),
            ),
          ],
        ),
      ],
    );
  }
}

// Steps for a permission that is not granted; none when the device cannot grant it.
final class _StepList extends StatelessWidget {
  const _StepList({required this.permission, this.status});

  final PermissionKind permission;
  final PermissionStatus? status;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final strings = context.gdStrings;
    if (status == null || status == PermissionStatus.unavailable) return const SizedBox.shrink();

    final isPopup = status == PermissionStatus.denied;
    final steps = [
      if (permission.isRestrictedSetting) _StepData(body: strings.permissionGuideRestrictedBody, title: strings.permissionGuideRestrictedTitle),
      _StepData(
        event: isPopup ? const PermissionGuideRequestEvent() : const PermissionGuideOpenSettingsEvent(),
        action: isPopup ? strings.permissionGuideAllowAction : strings.permissionGuideOpenSettingsAction,
        body: isPopup ? strings.permissionGuideTurnOnPopupBody : strings.permissionGuideTurnOnSettingsBody,
        title: strings.permissionGuideTurnOnTitle(permission.label.call(strings)),
      ),
      if (!isPopup) _StepData(body: strings.permissionGuideComeBackBody, title: strings.permissionGuideComeBackTitle),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(GDRadius.tile),
      ),
      child: Column(
        children: [
          for (final (index, step) in steps.indexed) ...[
            if (index > 0) Divider(color: colors.line, height: 1.0, thickness: 1.0),
            _StepRow(number: index + 1, step: step),
          ],
        ],
      ),
    );
  }
}

final class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.number});

  final _StepData step;
  final int number;

  static const double _numberSize = 24.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.gdColors;
    final textStyles = context.gdTextStyles;
    final action = step.action;
    final event = step.event;
    final hasAction = action != null && event != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: GDSpacing.l, vertical: GDSpacing.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: GDSpacing.m,
        children: [
          SizedBox.square(
            dimension: _numberSize,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: hasAction ? colors.text : null,
                border: hasAction ? null : Border.all(color: colors.line),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text('$number', style: textStyles.label.copyWith(color: hasAction ? colors.background : colors.textSecondary)),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.title, style: textStyles.body.copyWith(fontWeight: FontWeight.w500)),
                Text(
                  step.body,
                  style: textStyles.label.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          if (hasAction) FilledButton(onPressed: () => context.read<PermissionGuideBloc>().add(event), child: Text(action)),
        ],
      ),
    );
  }
}

@immutable
final class _StepData {
  const _StepData({required this.body, required this.title, this.event, this.action});

  final PermissionGuideEvent? event;
  final String? action;
  final String body;
  final String title;
}
