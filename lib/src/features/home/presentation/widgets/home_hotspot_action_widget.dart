import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../base/routes/router.dart';
import '../../../../../l10n/gd_strings.dart';
import '../../../../shared/permissions/domain/entities/permission_kind_enum.dart';
import '../../../hotspot/presentation/blocs/hotspot_bloc.dart';
import 'home_quick_action_widget.dart';

// Switches the hotspot through the HotspotBloc HomePage provides, and is filled while it is on.
final class HomeHotspotActionWidget extends StatelessWidget {
  const HomeHotspotActionWidget({super.key});

  static void _onStateChanged(BuildContext context, HotspotState state) {
    switch (state) {
      case HotspotAccessMissingState():
        // A grant does not go on with the switch: on a slow phone, opening Settings again while it still closes ran out of time.
        unawaited(context.push(GDRoutes.permissionGuideOf(PermissionKind.hotspotControl)));
      case HotspotSwitchErrorState(:final getMessage):
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(getMessage.call(context.gdStrings))));
      case HotspotLoadingState() || HotspotChangedState() || HotspotSwitchingState():
        break;
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<HotspotBloc, HotspotState>(
    listener: _onStateChanged,
    builder: (_, state) => HomeQuickActionWidget(
      icon: RemixIcons.wifi_line,
      label: context.gdStrings.homeHotspotAction,
      isOn: state.isEnabled,
      // While the state is unknown a tap asks for on, which changes nothing when it already is.
      onPressed: state is HotspotSwitchingState ? null : () => context.read<HotspotBloc>().add(HotspotSwitchEvent(isEnabled: !(state.isEnabled ?? false))),
    ),
  );
}
