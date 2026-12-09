import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../base/define/theme/gd_theme.dart';
import '../blocs/settings_modules_bloc.dart';
import 'settings_view.dart';

final class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => Theme(
    data: GDTheme.settings,
    child: BlocProvider(create: (_) => SettingsModulesBloc(), child: const SettingsView()),
  );
}
