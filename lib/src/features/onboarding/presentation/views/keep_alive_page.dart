import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/keep_alive_bloc.dart';
import 'keep_alive_view.dart';

final class KeepAlivePage extends StatelessWidget {
  const KeepAlivePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => KeepAliveBloc(),
    child: const KeepAliveView(),
  );
}
