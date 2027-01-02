import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/apps_bloc.dart';
import 'apps_view.dart';

final class AppsPage extends StatelessWidget {
  const AppsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => AppsBloc(),
    child: const AppsView(),
  );
}
