import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'base/define/theme/gd_colors.dart';
import 'base/define/theme/gd_theme.dart';
import 'base/routes/router.dart';
import 'l10n/gd_strings.dart';
import 'src/shared/locale/presentation/blocs/app_locale_bloc.dart';

final class GHDeckApp extends StatefulWidget {
  const GHDeckApp({super.key, this.initialLocation = GDRoutes.home});

  final String initialLocation;

  @override
  State<GHDeckApp> createState() => _GHDeckAppState();
}

final class _GHDeckAppState extends State<GHDeckApp> {
  late final GoRouter _router = createRouter(widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => AppLocaleBloc(),
    child: BlocBuilder<AppLocaleBloc, AppLocaleState>(
      buildWhen: (previous, next) => previous is AppLocaleLoadingState || previous.preference != next.preference,
      builder: (_, state) => switch (state) {
        AppLocaleLoadingState() => ColoredBox(color: GDColors.lock.background),
        AppLocaleLoadedState() || AppLocaleLoadErrorState() || AppLocaleSavingState() || AppLocaleChangeErrorState() => _LocalizedApp(
          router: _router,
          languageCode: state.preference.languageCode,
        ),
      },
    ),
  );
}

final class _LocalizedApp extends StatelessWidget {
  const _LocalizedApp({required this.router, this.languageCode});

  final GoRouter router;
  final String? languageCode;

  // A null locale lets Flutter pick the phone language when it is en or vi, else the first supported locale (en).
  @override
  Widget build(BuildContext context) {
    final languageCode = this.languageCode;

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      locale: languageCode == null ? null : Locale(languageCode),
      localizationsDelegates: GDLocalizations.localizationsDelegates,
      onGenerateTitle: (context) => context.gdStrings.appTitle,
      routerConfig: router,
      supportedLocales: GDLocalizations.supportedLocales,
      theme: GDTheme.lock,
    );
  }
}
