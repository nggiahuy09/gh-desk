import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../clock/domain/entities/clock_precision_enum.dart';
import '../../../clock/presentation/blocs/clock_bloc.dart';
import 'home_view.dart';

final class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

// Kept alive while another shell page shows, so the clock keeps ticking and coming back never shows it loading.
final class _HomePageState extends State<HomePage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocProvider(
      create: (_) => ClockBloc(precision: ClockPrecision.minute),
      child: const HomeView(),
    );
  }
}
