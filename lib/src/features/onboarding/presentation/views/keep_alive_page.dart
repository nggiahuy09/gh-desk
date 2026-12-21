import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../base/routes/router.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../data/datasources/keep_alive_platform_datasrc.dart';

final class KeepAlivePage extends StatefulWidget {
  const KeepAlivePage({super.key});

  @override
  State<KeepAlivePage> createState() => _KeepAlivePageState();
}

final class _KeepAlivePageState extends State<KeepAlivePage> {
  final _platform = KeepAlivePlatformDatasource();
  late final AppLifecycleListener _lifecycle;
  KeepAliveStatus? _status;
  bool _busy = false;
  bool _failed = false;
  bool _showAutoStartFallback = false;
  int _readVersion = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    unawaited(_refresh());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final version = ++_readVersion;
    try {
      final status = await _platform.read();
      if (!mounted || version != _readVersion) return;
      setState(() {
        _status = status;
        _failed = false;
      });
    } on PlatformException {
      if (!mounted || version != _readVersion) return;
      setState(() => _failed = true);
    }
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await action.call();
    } on PlatformException {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openAutoStart() => _perform(() async {
    final opened = await _platform.openAutoStartSettings();
    if (mounted) setState(() => _showAutoStartFallback = !opened);
  });

  Future<void> _confirm(KeepAliveStep step, {required bool confirmed}) => _perform(() async {
    await _platform.confirm(step, confirmed: confirmed);
    if (mounted) await _refresh();
  });

  Future<void> _leave() => _perform(() async {
    await _platform.dismissIntro();
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(GDRoutes.home);
    }
  });

  @override
  Widget build(BuildContext context) => Theme(
    data: GDTheme.settings,
    child: Scaffold(
      body: SafeArea(
        child: _KeepAliveContent(
          status: _status,
          busy: _busy,
          failed: _failed,
          showAutoStartFallback: _showAutoStartFallback,
          onBatterySettings: () => _perform(_platform.openBatterySettings),
          onAutoStart: _openAutoStart,
          onConfirm: _confirm,
          onLeave: _leave,
          onRetry: _refresh,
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
    final complete = status != null && status.isBatteryExempt && (!status.isColorOs || status.confirmedSteps.length == KeepAliveStep.values.length);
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
