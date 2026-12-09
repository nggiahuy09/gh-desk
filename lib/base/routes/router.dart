import 'package:go_router/go_router.dart';

import '../../src/features/home/presentation/views/home_page.dart';
import '../../src/features/settings/presentation/views/settings_page.dart';

abstract final class GDRoutes {
  static const home = '/';
  static const settings = '/settings';
}

GoRouter createRouter([String initialLocation = GDRoutes.home]) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: GDRoutes.home, builder: (_, _) => const HomePage()),
    GoRoute(path: GDRoutes.settings, builder: (_, _) => const SettingsPage()),
  ],
);
