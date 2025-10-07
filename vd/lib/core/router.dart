import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vd/Screens/LoginScreen.dart';
import 'package:vd/Screens/RoleSelectionScreen.dart';
import 'package:vd/Screens/SignUpScreen.dart';
import 'package:vd/Screens/SplashScreen.dart';

class AppRouter {
  static const String splashRoute = '/';
  static const String roleSelectionRoute = '/select-role';
  static const String loginRoute = '/login/:role';
  // ✅ Step 2: Define a route name for the sign-up screen
  static const String signUpRoute = '/signup/:role';

  static final GoRouter router = GoRouter(
    initialLocation: splashRoute,
    routes: <RouteBase>[
      // Splash Screen Route
      GoRoute(
        path: splashRoute,
        builder: (BuildContext context, GoRouterState state) {
          return const SplashScreen();
        },
      ),
      // Role Selection Route
      GoRoute(
        path: roleSelectionRoute,
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const RoleSelectionScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          );
        },
      ),
      // Login Screen Route
      GoRoute(
        path: loginRoute,
        builder: (BuildContext context, GoRouterState state) {
          final role = state.pathParameters['role'] ?? 'patient';
          return LoginScreen(role: role);
        },
      ),
      // ✅ Step 3: Add the GoRoute for the Sign-Up Screen
      GoRoute(
        path: signUpRoute,
        builder: (BuildContext context, GoRouterState state) {
          // It also takes a 'role' parameter to show the correct form.
          final role = state.pathParameters['role'] ?? 'patient';
          return SignUpScreen(role: role);
        },
      ),
    ],
    // Optional: Add an error builder for handling unknown routes
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(child: Text('Error: ${state.error?.message}')),
    ),
  );
}
