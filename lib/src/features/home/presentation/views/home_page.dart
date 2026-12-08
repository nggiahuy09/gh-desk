import 'package:flutter/material.dart';

import '../../../../../base/define/theme/gd_dimens.dart';
import '../../../../../base/define/theme/gd_theme.dart';
import '../../../../../l10n/gd_strings.dart';

final class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.gdStrings;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: GDSpacing.s,
          children: [
            Text(strings.appTitle),
            Text(strings.appTagline, style: context.gdTextStyles.body.copyWith(color: context.gdColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
