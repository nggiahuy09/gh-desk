import 'package:go_router/go_router.dart';

import '../../src/features/home/presentation/views/home_page.dart';

abstract final class GDRoutes {
  static const home = '/';
}

GoRouter createRouter() {
  return GoRouter(
    initialLocation: GDRoutes.home,
    routes: [
      GoRoute(path: GDRoutes.home, builder: (_, _) => const HomePage()),
    ],
  );
}
