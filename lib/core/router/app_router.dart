import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_provider.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/home/presentation/home_screen.dart';

class AppRouter {
  AppRouter(this._authProvider) {
    router = GoRouter(
      initialLocation: homePath,
      refreshListenable: _authProvider,
      redirect: (context, state) {
        if (_authProvider.isInitializing) {
          return null;
        }

        final isOnLogin = state.matchedLocation == loginPath;
        final isAuthenticated = _authProvider.isAuthenticated;

        if (!isAuthenticated && !isOnLogin) {
          return loginPath;
        }

        if (isAuthenticated && isOnLogin) {
          return homePath;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: loginPath,
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: homePath,
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),
      ],
    );
  }

  static const String loginPath = '/login';
  static const String homePath = '/home';

  final AuthProvider _authProvider;
  late final GoRouter router;
}
