import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show unit;
import 'package:go_router/go_router.dart';

import 'base/define/theme/gd_theme.dart';
import 'base/routes/router.dart';
import 'di/di.dart';
import 'l10n/gd_strings.dart';
import 'src/features/onboarding/domain/repositories/keep_alive_repo.dart';
import 'src/features/onboarding/domain/usecases/read_keep_alive_uc.dart';
import 'src/shared/foreground/presentation/blocs/foreground_status_bloc.dart';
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
  void initState() {
    super.initState();
    if (GDRoutes.supportsKeepAlive && widget.initialLocation == GDRoutes.home) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showKeepAliveIntro());
    }
  }

  Future<void> _showKeepAliveIntro() async {
    if (!mounted) return;
    final result = await ReadKeepAliveUseCase(getIt.get<KeepAliveRepository>()).execute(unit);
    final status = result.toNullable();
    if (!mounted || status == null || !status.isColorOs || status.isIntroDismissed) return;
    if (_router.routerDelegate.currentConfiguration.lastOrNull?.route.path == GDRoutes.home) {
      await _router.push<void>(GDRoutes.keepAlive);
    }
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => AppLocaleBloc()),
      BlocProvider(create: (_) => ForegroundStatusBloc()),
    ],
    // Shown at once in the phone language, so a slow or failing database never keeps the screen empty.
    child: BlocSelector<AppLocaleBloc, AppLocaleState, String?>(
      selector: (state) => state.preference.languageCode,
      builder: (_, languageCode) => _LocalizedApp(router: _router, languageCode: languageCode),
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
