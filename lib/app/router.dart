import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/dictionary/presentation/dictionary_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/lessons/presentation/lesson_screen.dart';
import '../features/lessons/presentation/lessons_catalog_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/review/presentation/review_screen.dart';
import 'widgets/app_shell.dart';

GoRouter buildRouter() {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/lessons',
                builder: (context, state) => const LessonsCatalogScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/review',
                builder: (context, state) => const ReviewScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/lesson/:id',
        builder: (context, state) =>
            LessonScreen(lessonId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/dictionary',
        builder: (context, state) => const DictionaryScreen(),
      ),
    ],
  );
}
