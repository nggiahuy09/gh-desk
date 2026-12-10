import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../clock/domain/entities/clock_precision_enum.dart';
import '../../../clock/presentation/blocs/clock_bloc.dart';
import 'home_view.dart';

final class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ClockBloc(precision: ClockPrecision.minute),
    child: const HomeView(),
  );
}
