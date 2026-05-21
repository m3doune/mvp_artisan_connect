import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_strings.dart';
import '../presentation/screens/auth/splash_screen.dart';
import '../presentation/screens/auth/sign_in_screen.dart';
import '../presentation/screens/auth/onboarding_screen.dart';
import '../presentation/screens/shell/app_shell.dart';
import '../presentation/screens/search/home_screen.dart';
import '../presentation/screens/search/search_results_screen.dart';
import '../presentation/screens/search/artisan_detail_screen.dart';
import '../presentation/screens/shell/activity_screen.dart';
import '../presentation/screens/shell/messages_screen.dart';
import '../presentation/screens/shell/profile_screen.dart';
import '../presentation/screens/kyc/kyc_status_screen.dart';
import '../services/notification_service.dart';
import 'auth_providers.dart';
import 'providers.dart';

/// GoRouter configuration with auth-guarded navigation.
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final profileState = ref.watch(profileStateProvider);

  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/splash',
    refreshListenable: _RouterRefreshNotifier(ref),
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      final isAuthenticated = authState.value != null;
      final profile = profileState.value;
      final hasCompletedOnboarding = profile?.hasCompletedOnboarding ?? false;

      final location = state.matchedLocation;

      // Loading → stay on splash
      if (isLoading) {
        return location == '/splash' ? null : '/splash';
      }

      // Not authenticated → sign in
      if (!isAuthenticated) {
        return location == '/sign-in' ? null : '/sign-in';
      }

      // Authenticated but no onboarding → onboarding
      if (!hasCompletedOnboarding) {
        return location == '/onboarding' ? null : '/onboarding';
      }

      // Authenticated + onboarding complete → redirect away from auth screens
      if (location == '/sign-in' || location == '/onboarding' || location == '/splash') {
        return '/home';
      }

      return null; // No redirect needed
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (_, __) => const SignInScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (_, __) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/activity', builder: (_, __) => const ActivityScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/messages', builder: (_, __) => const MessagesScreen())],
          ),
      StatefulShellBranch(
        routes: [GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen())],
      ),
    ],
  ),
  // KYC status route (accessible from notifications and navigation).
  GoRoute(
    path: '/kyc-status/:artisanId',
    builder: (context, state) {
      final artisanId = state.pathParameters['artisanId']!;
      return KycStatusScreen(artisanId: artisanId);
    },
  ),
  // Search results route (Plan 03 — full implementation pending).
  GoRoute(
    path: '/search',
    builder: (context, state) {
      final query = state.uri.queryParameters['query'];
      final category = state.uri.queryParameters['category'];
      final zone = state.uri.queryParameters['zone'];
      return SearchResultsScreen(
        query: query,
        categorySlug: category,
        zoneName: zone,
      );
    },
  ),
  // Artisan detail route (Plan 04 — full implementation).
  GoRoute(
    path: '/artisan/:id',
    builder: (context, state) {
      final artisanId = state.pathParameters['id']!;
      return ArtisanDetailScreen(artisanId: artisanId);
    },
  ),
  // Booking create placeholder route (Phase 4 — full implementation pending).
  GoRoute(
    path: '/booking/create',
    builder: (context, state) {
      return Scaffold(
        appBar: AppBar(title: const Text('Réservation')),
        body: const Center(
          child: Text(AppStrings.bookingPlaceholder),
        ),
      );
    },
  ),
    ],
  );
});

/// Helper class that notifies GoRouter of auth state changes.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    final nhost = ref.read(nhostClientProvider);
    _subscription = nhost.auth.addAuthStateChangedCallback((_) {
      notifyListeners();
    });
  }

  late final void Function() _subscription;

  @override
  void dispose() {
    _subscription();
    super.dispose();
  }
}
