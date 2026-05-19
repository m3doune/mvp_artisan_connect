import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_strings.dart';
import 'auth_providers.dart';
import 'providers.dart';

/// GoRouter configuration with auth-guarded navigation.
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final profileState = ref.watch(profileStateProvider);

  return GoRouter(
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

// ============================================================================
// Placeholder screens — will be implemented in subsequent plans.
// ============================================================================

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          AppStrings.signInButton,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.onboardingTitle)),
      body: const Center(child: Text('Onboarding')),
    );
  }
}

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(index),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home), label: AppStrings.navHome),
          BottomNavigationBarItem(icon: const Icon(Icons.list_alt), label: AppStrings.navActivity),
          BottomNavigationBarItem(icon: const Icon(Icons.message), label: AppStrings.navMessages),
          BottomNavigationBarItem(icon: const Icon(Icons.person), label: AppStrings.navProfile),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Home')));
}

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Activity')));
}

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Messages')));
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Profile')));
}
