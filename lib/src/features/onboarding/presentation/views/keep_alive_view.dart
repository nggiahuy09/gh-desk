import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../base/routes/router.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../domain/entities/keep_alive_status.dart';
import '../blocs/keep_alive_bloc.dart';

final class KeepAliveView extends StatefulWidget {
  const KeepAliveView({super.key});

  @override
  State<KeepAliveView> createState() => _KeepAliveViewState();
}

final class _KeepAliveViewState extends State<KeepAliveView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => _dispatch(const KeepAliveRefreshEvent()));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _dispatch(KeepAliveEvent event) => context.read<KeepAliveBloc>().add(event);

  @override
  Widget build(BuildContext context) => Theme(
    data: GDTheme.settings,
    child: Scaffold(
      body: SafeArea(
        child: BlocConsumer<KeepAliveBloc, KeepAliveState>(
          listenWhen: (_, next) => next is KeepAliveExitState,
          listener: (context, _) => context.canPop() ? context.pop() : context.go(GDRoutes.home),
          builder: (_, state) => _KeepAliveContent(
            status: state.status,
            busy: state is KeepAliveBusyState,
            failed: state is KeepAliveErrorState,
            showAutoStartFallback: state.showAutoStartFallback,
            onBatterySettings: () => _dispatch(const KeepAliveOpenBatterySettingsEvent()),
            onAutoStart: () => _dispatch(const KeepAliveOpenAutoStartEvent()),
            onConfirm: (step, {required confirmed}) => _dispatch(KeepAliveConfirmStepEvent(step, confirmed: confirmed)),
            onLeave: () => _dispatch(const KeepAliveLeaveEvent()),
            onRetry: () => _dispatch(const KeepAliveRetryEvent()),
          ),
        ),
      ),
    ),
  );
}

final class _KeepAliveContent extends StatelessWidget {
  const _KeepAliveContent({
    required this.status,
    required this.busy,
    required this.failed,
    required this.showAutoStartFallback,
    required this.onBatterySettings,
    required this.onAutoStart,
    required this.onConfirm,
    required this.onLeave,
    required this.onRetry,
  });

  final KeepAliveStatus? status;
  final bool busy;
  final bool failed;
  final bool showAutoStartFallback;
  final void Function() onBatterySettings;
  final void Function() onAutoStart;
  final void Function(KeepAliveStep, {required bool confirmed}) onConfirm;
  final void Function() onLeave;
  final void Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;
    final status = this.status;
    final complete = status?.isComplete ?? false;
    return ListView(
      padding: const EdgeInsets.all(GDSpacing.l),
      children: [
        Row(
          spacing: GDSpacing.m,
          children: [
            Expanded(child: Text(strings.keepAliveTitle, style: context.gdTextStyles.value)),
            OutlinedButton(onPressed: busy ? null : onLeave, child: Text(complete ? strings.keepAliveDoneAction : strings.keepAliveLaterAction)),
          ],
        ),
        Text(strings.keepAliveBody, style: context.gdTextStyles.body),
        if (failed)
          ListTile(
            title: Text(strings.keepAliveError),
            trailing: TextButton(onPressed: busy ? null : onRetry, child: Text(strings.keepAliveRetryAction)),
          )
        else if (status == null)
          const LinearProgressIndicator(),
        if (status != null) ...[
          ListTile(
            leading: Icon(status.isBatteryExempt ? RemixIcons.check_line : RemixIcons.battery_line),
            title: Text(strings.keepAliveBatteryTitle),
            subtitle: Text(status.isBatteryExempt ? strings.keepAliveBatteryEnabled : strings.keepAliveBatteryBody),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(onPressed: busy ? null : onBatterySettings, child: Text(strings.keepAliveOpenSettingsAction)),
          ),
          if (status.isColorOs) ...[
            for (final step in KeepAliveStep.values) ...[
              CheckboxListTile(
                controlAffinity: ListTileControlAffinity.leading,
                value: status.confirmedSteps.contains(step),
                onChanged: busy ? null : (value) => onConfirm.call(step, confirmed: value ?? false),
                title: Text(switch (step) {
                  KeepAliveStep.autoStart => strings.keepAliveAutoStartTitle,
                  KeepAliveStep.backgroundActivity => strings.keepAliveBackgroundTitle,
                  KeepAliveStep.recentsLock => strings.keepAliveRecentsTitle,
                }),
                subtitle: Text(switch (step) {
                  KeepAliveStep.autoStart => showAutoStartFallback ? strings.keepAliveAutoStartFallback : strings.keepAliveAutoStartBody,
                  KeepAliveStep.backgroundActivity => strings.keepAliveBackgroundBody,
                  KeepAliveStep.recentsLock => strings.keepAliveRecentsBody,
                }),
              ),
              if (step == KeepAliveStep.autoStart)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(onPressed: busy ? null : onAutoStart, child: Text(strings.keepAliveOpenAutoStartAction)),
                ),
            ],
          ],
        ],
      ],
    );
  }
}
