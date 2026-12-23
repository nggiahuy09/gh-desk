import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../di/di.dart';
import '../../../../shared/feature_registry/presentation/feature_pages.dart';
import '../../../reminders/presentation/blocs/reminder_card/reminder_card_bloc.dart';
import '../blocs/shell_bloc.dart';
import 'shell_view.dart';

final class ShellPage extends StatelessWidget {
  const ShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = getIt.get<FeaturePages>();

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ShellBloc(pageModuleIds: pages.moduleIds)),
        BlocProvider(create: (_) => ReminderCardBloc()),
      ],
      child: ShellView(pages: pages),
    );
  }
}
