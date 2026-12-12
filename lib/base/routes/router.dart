import 'package:go_router/go_router.dart';

import '../../src/features/settings/presentation/views/settings_page.dart';
import '../../src/features/shell/presentation/views/shell_page.dart';
import '../../src/features/weather/presentation/views/city_search_page.dart';
import '../../src/shared/permissions/domain/entities/permission_kind_enum.dart';
import '../../src/shared/permissions/presentation/views/permission_guide_page.dart';

abstract final class GDRoutes {
  static const home = '/';
  static const settings = '/settings';
  static const citySearch = '/settings/city';
  static const permissionGuide = '/permission/:kind';

  static String permissionGuideOf(PermissionKind kind) => '/permission/${kind.name}';

  // A route with a kind the app does not know has no guide to show.
  static PermissionKind? permissionKindOf(GoRouterState state) => PermissionKind.values.asNameMap()[state.pathParameters['kind']];
}

GoRouter createRouter([String initialLocation = GDRoutes.home]) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: GDRoutes.home, builder: (_, _) => const ShellPage()),
    GoRoute(path: GDRoutes.settings, builder: (_, _) => const SettingsPage()),
    GoRoute(path: GDRoutes.citySearch, builder: (_, _) => const CitySearchPage()),
    GoRoute(
      path: GDRoutes.permissionGuide,
      redirect: (_, state) => GDRoutes.permissionKindOf(state) == null ? GDRoutes.home : null,
      builder: (_, state) => PermissionGuidePage(permission: GDRoutes.permissionKindOf(state)!),
    ),
  ],
);
