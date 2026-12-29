import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/page_transitions.dart';
import 'package:melodix/features/auth/auth_controller.dart';
import 'package:melodix/features/auth/login_screen.dart';
import 'package:melodix/features/auth/register_screen.dart';
import 'package:melodix/features/home/home_screen.dart';
import 'package:melodix/features/playlists/library_screen.dart';
import 'package:melodix/features/profile/profile_screen.dart';
import 'package:melodix/features/search/search_result.dart';
import 'package:melodix/features/search/search_screen.dart';
import 'package:melodix/features/shell/animated_branch_container.dart';
import 'package:melodix/features/shell/main_shell.dart';
import 'package:melodix/features/splash/splash_screen.dart';
import 'package:melodix/features/youtube/youtube_watch_screen.dart';

class _AuthRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh();
  ref.listen(authControllerProvider, (_, _) => refresh.ping());
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final loggedIn = ref.read(authControllerProvider) != null;
      final location = state.matchedLocation;
      final onSplash = location == '/splash';
      final onAuthPage = location == '/login' || location == '/register';

      if (onSplash) {
        return null;
      }
      if (!loggedIn && !onAuthPage) {
        return '/login';
      }
      if (loggedIn && onAuthPage) {
        return '/inicio';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => melodixInstantPage(
          key: state.pageKey,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => melodixAuthPage(
          key: state.pageKey,
          beginOffset: const Offset(-0.04, 0),
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) => melodixAuthPage(
          key: state.pageKey,
          beginOffset: const Offset(0.04, 0),
          child: const RegisterScreen(),
        ),
      ),
      StatefulShellRoute(
        pageBuilder: (context, state, navigationShell) {
          return melodixFadePage(
            key: state.pageKey,
            child: MainShell(navigationShell: navigationShell),
          );
        },
        navigatorContainerBuilder: (context, navigationShell, children) {
          return AnimatedBranchContainer(
            currentIndex: navigationShell.currentIndex,
            children: children,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inicio',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/buscar',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/biblioteca',
                builder: (context, state) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/perfil',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/watch/:videoId',
        pageBuilder: (context, state) {
          final videoId = state.pathParameters['videoId'] ?? '';
          final extra = state.extra;
          final result = extra is SearchResult
              ? extra
              : SearchResult(
                  videoId: videoId,
                  title: 'YouTube',
                  channelTitle: 'YouTube',
                );
          return melodixFadePage(
            key: state.pageKey,
            child: YoutubeWatchScreen(result: result),
          );
        },
      ),
    ],
  );
});
