import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../base/define/theme/gd_theme.dart';
import '../../../battery/presentation/blocs/battery_settings/battery_settings_bloc.dart';
import '../../../weather/presentation/blocs/weather_settings/weather_settings_bloc.dart';
import '../blocs/settings_modules_bloc.dart';
import 'settings_view.dart';

final class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => Theme(
    data: GDTheme.settings,
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SettingsModulesBloc()),
        // Created when their section first shows.
        BlocProvider(create: (_) => WeatherSettingsBloc()),
        BlocProvider(create: (_) => BatterySettingsBloc()),
      ],
      child: const SettingsView(),
    ),
  );
}
