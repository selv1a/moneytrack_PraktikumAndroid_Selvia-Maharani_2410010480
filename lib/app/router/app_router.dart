import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/accounts/presentation/account_form_screen.dart';
import '../../features/accounts/presentation/account_list_screen.dart';
import '../../features/categories/presentation/category_form_screen.dart';
import '../../features/categories/presentation/category_list_screen.dart';
import '../../features/categories/presentation/tag_management_screen.dart';
import '../../features/dashboard/presentation/placeholder_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/onboarding/presentation/create_profile_screen.dart';
import '../../features/onboarding/presentation/pin_setup_screen.dart';
import '../../features/onboarding/presentation/pin_unlock_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/profile/presentation/auth_provider.dart';
import '../../features/profile/presentation/auth_state.dart';
import '../../features/workspace/presentation/create_workspace_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';

class Routes {
  Routes._();
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String createProfile = '/profile/create';
  static const String pinSetup = '/pin-setup';
  static const String pinUnlock = '/pin-unlock';
  static const String createWorkspace = '/workspace/create';
  static const String home = '/home';
  static const String transactions = '/transactions';
  static const String budget = '/budget';
  static const String reports = '/reports';
  static const String profile = '/profile';
  static const String accounts = '/accounts';
  static const String accountNew = '/accounts/new';
  static const String categories = '/categories';
  static const String categoryNew = '/categories/new';
  static const String tags = '/tags';
}

/// Router yang reaktif terhadap perubahan auth state.
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authAsync = ref.read(authStateProvider);
      final location = state.matchedLocation;

      // Sedang loading bootstrap → biarkan di splash
      // Splash hanya saat bootstrap pertama. Saat refresh (mis. ganti
      // workspace) tetap di halaman sekarang.
      if (authAsync.isLoading) {
        if (authAsync.hasValue) return null;
        return location == Routes.splash ? null : Routes.splash;
      }

      // Error → tampilkan splash dengan error (atau halaman error nanti)
      if (authAsync.hasError) {
        return location == Routes.splash ? null : Routes.splash;
      }

      final auth = authAsync.requireValue;

      return switch (auth) {
        AuthLoading() => Routes.splash,
        AuthNeedsOnboarding() =>
          _allowed(location, const [
            Routes.welcome,
            Routes.createProfile,
            Routes.pinSetup,
          ])
              ? null
              : Routes.welcome,
        AuthNeedsPin() =>
          _allowed(location, const [Routes.pinUnlock])
              ? null
              : Routes.pinUnlock,
        AuthNeedsWorkspace() =>
          _allowed(location, const [Routes.createWorkspace])
              ? null
              : Routes.createWorkspace,
        AuthReady() => _inMainApp(location) ? null : Routes.home,
      };
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.welcome,
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(
        path: Routes.createProfile,
        builder: (_, _) => const CreateProfileScreen(),
      ),
      GoRoute(
        path: Routes.pinSetup,
        builder: (_, state) => PinSetupScreen(
          displayName: state.uri.queryParameters['name'] ?? '',
        ),
      ),
      GoRoute(
        path: Routes.pinUnlock,
        builder: (_, _) => const PinUnlockScreen(),
      ),
      GoRoute(
        path: Routes.createWorkspace,
        builder: (_, _) => const CreateWorkspaceScreen(),
      ),
      // P3: layar di luar shell (tampil penuh, tanpa bottom nav)
      GoRoute(
        path: Routes.accounts,
        builder: (_, _) => const AccountListScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, _) => const AccountFormScreen(),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (_, state) =>
                AccountFormScreen(accountId: state.pathParameters['id']),
          ),
        ],
      ),
      GoRoute(
        path: Routes.categories,
        builder: (_, _) => const CategoryListScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, state) => CategoryFormScreen(
              initialType: state.uri.queryParameters['type'],
            ),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (_, state) =>
                CategoryFormScreen(categoryId: state.pathParameters['id']),
          ),
        ],
      ),
      GoRoute(
        path: Routes.tags,
        builder: (_, _) => const TagManagementScreen(),
      ),
      // Main app — 5 tab
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.home,
              builder: (_, _) =>
                  const PlaceholderScreen(title: 'Home', icon: Icons.home),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.transactions,
              builder: (_, _) => const PlaceholderScreen(
                  title: 'Transaksi', icon: Icons.receipt_long),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.budget,
              builder: (_, _) => const PlaceholderScreen(
                  title: 'Anggaran', icon: Icons.pie_chart),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.reports,
              builder: (_, _) => const PlaceholderScreen(
                  title: 'Laporan', icon: Icons.bar_chart),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.profile,
              builder: (_, _) => const ProfileScreen(),
            ),
          ]),
        ],
      ),
    ],
  );
});

const _mainAppRoutes = <String>[
  Routes.home,
  Routes.transactions,
  Routes.budget,
  Routes.reports,
  Routes.profile,
  Routes.accounts,
  Routes.categories,
  Routes.tags,
];

/// Halaman utama termasuk sub-route-nya (mis. /accounts/new, /accounts/xx/edit).
bool _inMainApp(String location) => _mainAppRoutes
    .any((r) => location == r || location.startsWith('$r/'));

bool _allowed(String location, List<String> allowed) => allowed.contains(location);

/// Bridge Riverpod → GoRouter refreshListenable.
///
/// Setiap kali authStateProvider berubah (login, logout, dsb),
/// router akan re-run `redirect`.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(authStateProvider, (_, _) => notifyListeners());
  }
}

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Anggaran',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
