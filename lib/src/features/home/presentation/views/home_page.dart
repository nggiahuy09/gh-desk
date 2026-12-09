import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../base/routes/router.dart';
import '../../../../../l10n/gd_strings.dart';

final class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;
    final colors = context.gdColors;

    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: GDSpacing.s,
              children: [
                Text(strings.appTitle),
                Text(strings.appTagline, style: context.gdTextStyles.body.copyWith(color: colors.textSecondary)),
              ],
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: IconButton(
                color: colors.textTertiary,
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push(GDRoutes.settings),
                tooltip: strings.homeSettingsAction,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
