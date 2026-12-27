import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gnm_navigator/features/home/presentation/home_screen.dart';
import 'package:gnm_navigator/features/learning/presentation/course_catalog_screen.dart';
import 'package:gnm_navigator/features/library/presentation/library_screen.dart';
import 'package:gnm_navigator/features/practice/presentation/practice_screen.dart';
import 'package:gnm_navigator/features/progress/presentation/progress_screen.dart';
import 'package:gnm_navigator/shared/presentation/app_shell.dart';

/// Provides the application router and owns its lifecycle.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/learning', builder: (context, state) => const CourseCatalogScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/library', builder: (context, state) => const LibraryScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/practice', builder: (context, state) => const PracticeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/progress', builder: (context, state) => const ProgressScreen()),
          ]),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
