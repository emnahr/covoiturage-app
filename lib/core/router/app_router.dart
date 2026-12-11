import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/profile/presentation/profile_providers.dart';
import '../../features/profile/presentation/profile_setup_screen.dart';
import '../widgets/app_error_state.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRefresh = _AuthRouterRefresh();
  ref.listen(authSessionProvider, (_, _) => authRefresh.refresh());
  ref.listen(currentUserProfileProvider, (_, _) => authRefresh.refresh());

  final router = GoRouter(
    initialLocation: '/auth',
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final location = state.uri.path;
      final isAuthLocation = location == '/auth';
      final isAccountLocation = location == '/account';
      final isProfileSetupLocation = location == '/profile/setup';
      final sessionState = ref.read(authSessionProvider);

      if (sessionState.isLoading) {
        return isAuthLocation || isAccountLocation || isProfileSetupLocation
            ? null
            : '/auth';
      }

      if (sessionState.hasError) {
        return isAuthLocation ? null : '/auth';
      }

      final isAuthenticated = sessionState.asData?.value != null;
      if (!isAuthenticated) return isAuthLocation ? null : '/auth';

      final profileState = ref.read(currentUserProfileProvider);
      if (profileState.isLoading ||
          profileState.hasError ||
          profileState.asData?.value == null) {
        return isProfileSetupLocation ? null : '/profile/setup';
      }

      return isAuthLocation || isProfileSetupLocation ? '/' : null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      GoRoute(
        path: '/profile/setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/account',
        builder: (context, state) => const AuthScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: AppErrorState(
        title: 'Page unavailable',
        message:
            state.error?.toString() ??
            'The requested page could not be opened.',
        onRetry: () => context.go('/'),
      ),
    ),
  );

  ref.onDispose(() {
    router.dispose();
    authRefresh.dispose();
  });
  return router;
});

class _AuthRouterRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}
