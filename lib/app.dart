import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'base/define/theme/gd_theme.dart';
import 'base/routes/router.dart';
import 'l10n/gd_strings.dart';

final class GHDeckApp extends StatefulWidget {
  const GHDeckApp({super.key});

  @override
  State<GHDeckApp> createState() => _GHDeckAppState();
}

final class _GHDeckAppState extends State<GHDeckApp> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  // No `locale`: Flutter picks the phone language when it is en or vi, else the first supported locale (en).
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: GDLocalizations.localizationsDelegates,
    onGenerateTitle: (context) => context.gdStrings.appTitle,
    routerConfig: _router,
    supportedLocales: GDLocalizations.supportedLocales,
    theme: GDTheme.lock,
  );
}
