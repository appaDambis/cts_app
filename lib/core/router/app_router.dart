import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/tickets/screens/tickets_screen.dart';
import '../../features/tickets/screens/ticket_detail_screen.dart';
import '../../features/tickets/screens/create_ticket_screen.dart';
import '../../features/tickets/models/ticket_model.dart';
import '../../features/chat/screens/chat_screen.dart';
import '../../features/profile/screens/profile_screen.dart';

// Navigator keys for separating root and shell navigation stacks.
final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// GoRouter provider – rebuilds whenever auth state changes.
final routerProvider = Provider<GoRouter>((ref) {
  // Watch auth state so the router rebuilds on auth changes
  ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    debugLogDiagnostics: true,

    // ── Redirect Logic ──
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final location = state.matchedLocation;
      final isOnSplash = location == '/splash';
      final isOnAuth = location == '/login' || location == '/register';

      // While checking auth, stay on splash
      if (auth is AuthInitial || auth is AuthLoading) {
        return isOnSplash ? null : '/splash';
      }

      final isAuthenticated = auth is AuthAuthenticated;

      // Not logged in → go to login
      if (!isAuthenticated && !isOnAuth) return '/login';

      // Logged in but on auth page → go to dashboard
      if (isAuthenticated && (isOnAuth || isOnSplash)) return '/dashboard';

      return null; // No redirect needed
    },

    routes: [
      // Auth routes (full screen, no bottom nav)
      GoRoute(path: '/splash', builder: (c, s) => const SplashScreen()),
      GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
      GoRoute(path: '/register', builder: (c, s) => const RegisterScreen()),

      // Full-screen routes pushed over bottom nav
      GoRoute(
        path: '/tickets/create',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (c, s) => const CreateTicketScreen(),
      ),
      GoRoute(
        path: '/tickets/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) {
          final ticket = state.extra as TicketModel;
          return TicketDetailScreen(ticket: ticket);
        },
      ),

      // Bottom navigation shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/dashboard',
              builder: (c, s) => const DashboardScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/tickets',
              builder: (c, s) => const TicketsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/chat',
              builder: (c, s) => const ChatScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/profile',
              builder: (c, s) => const ProfileScreen(),
            ),
          ]),
        ],
      ),
    ],
  );
});
