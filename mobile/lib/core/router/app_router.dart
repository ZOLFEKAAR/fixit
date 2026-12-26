import 'package:go_router/go_router.dart';

import '../../features/auth/providers/session_provider.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../models/app_user.dart';
import '../../widgets/placeholder_screen.dart';
import '../extensions/context_extensions.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';

  static String home(UserRole role) => '/${role.name}';
}

/// All access redirects live here. The server remains the security boundary.
GoRouter createRouter(SessionProvider session) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: session,
    redirect: (context, state) {
      final path = state.matchedLocation;
      switch (session.status) {
        case SessionStatus.restoring ||
              SessionStatus.restoreFailed ||
              SessionStatus.suspended:
          return path == AppRoutes.splash ? null : AppRoutes.splash;
        case SessionStatus.signedOut:
          return path == AppRoutes.login ? null : AppRoutes.login;
        case SessionStatus.signedIn:
          final home = AppRoutes.home(session.session!.user.role);
          final allowed = path == home || path.startsWith('$home/');
          return allowed ? null : home;
      }
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, _) => PlaceholderScreen(title: context.l10n.signInTitle),
      ),
      for (final role in UserRole.values)
        GoRoute(
          path: AppRoutes.home(role),
          builder: (context, _) => PlaceholderScreen(
            title: context.l10n.homeTitle,
            notice: (session.session?.isOffline ?? false) ? context.l10n.offlineNotice : null,
            onSignOut: session.signOut,
          ),
        ),
    ],
  );
}
