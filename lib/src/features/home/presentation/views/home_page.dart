import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../battery/presentation/blocs/battery/battery_bloc.dart';
import '../../../battery/presentation/blocs/battery_alert/battery_alert_bloc.dart';
import '../../../clock/domain/entities/clock_precision_enum.dart';
import '../../../clock/presentation/blocs/clock_bloc.dart';
import '../../../hotspot/presentation/blocs/hotspot_bloc.dart';
import '../../../network/presentation/blocs/network_bloc.dart';
import '../../../water/presentation/blocs/water_bloc.dart';
import '../../../weather/presentation/blocs/weather/weather_bloc.dart';
import 'home_view.dart';

final class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

// Kept alive while another shell page shows, so the clock, weather, battery, water, network and hotspot keep going and coming back never shows them loading.
final class _HomePageState extends State<HomePage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ClockBloc(precision: ClockPrecision.minute)),
        BlocProvider(create: (_) => WeatherBloc()),
        BlocProvider(create: (_) => BatteryBloc()),
        BlocProvider(create: (_) => WaterBloc()),
        BlocProvider(create: (_) => NetworkBloc()),
        BlocProvider(create: (_) => HotspotBloc()),
        // No screen of its own; created with Home, not lazily, so the alerts run from the start.
        BlocProvider(create: (_) => BatteryAlertBloc(), lazy: false),
      ],
      child: const HomeView(),
    );
  }
}
