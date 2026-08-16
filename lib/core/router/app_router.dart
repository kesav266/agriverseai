import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/crop_recommendation/presentation/screens/crop_recommendation_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/disease_detection/presentation/screens/disease_detection_screen.dart';
import '../../features/disease_detection/presentation/screens/disease_prediction_result_screen.dart';
import '../logging/app_logger.dart';
import 'route_names.dart';
import 'shell/main_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  final logger = ref.read(loggerProvider);

  return GoRouter(
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: false,
    observers: [_RouterObserver(logger)],
    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final currentPath = state.matchedLocation;
      final isAuthRoute = currentPath.startsWith('/auth');
      final isOnboarding = currentPath == RouteNames.onboarding;
      final isSplash = currentPath == RouteNames.splash;

      // Splash redirects based on auth state
      if (isSplash) {
        return isAuthenticated ? RouteNames.dashboard : RouteNames.login;
      }

      // Unauthenticated users can only access auth routes
      if (!isAuthenticated && !isAuthRoute) {
        return RouteNames.login;
      }

      // Authenticated users should not see auth routes
      if (isAuthenticated && isAuthRoute) {
        return RouteNames.dashboard;
      }

      // Check onboarding status
      if (isAuthenticated && !authState.isOnboardingComplete && !isOnboarding) {
        return RouteNames.onboarding;
      }

      return null;
    },
    routes: [
      // Splash (redirects immediately)
      GoRoute(
        path: RouteNames.splash,
        builder: (_, __) => const SplashScreen(),
      ),

      // Auth routes (outside shell)
      GoRoute(path: RouteNames.login, builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: RouteNames.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RouteNames.otp,
        builder: (_, state) =>
            OtpVerificationScreen(verificationId: state.extra as String? ?? ''),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),

      // Main shell with bottom navigation
      ShellRoute(
        builder: (_, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: RouteNames.dashboard,
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            path: RouteNames.cropRecommend,
            builder: (_, __) => const CropRecommendationScreen(),
          ),
          GoRoute(
            path: RouteNames.diseaseDetect,
            builder: (_, __) => const DiseaseDetectionScreen(),
          ),
          GoRoute(
            path: RouteNames.diseaseResult,
            builder: (_, __) => const DiseasePredictionResultScreen(),
          ),
          GoRoute(
            path: RouteNames.services,
            pageBuilder: (_, __) => const NoTransitionPage(
              child: _PlaceholderScreen(title: 'AI Services'),
            ),
          ),
          GoRoute(
            path: RouteNames.community,
            pageBuilder: (_, __) => const NoTransitionPage(
              child: _PlaceholderScreen(title: 'Community'),
            ),
          ),
          GoRoute(
            path: RouteNames.voice,
            pageBuilder: (_, __) => const NoTransitionPage(
              child: _PlaceholderScreen(title: 'Voice Assistant'),
            ),
          ),
          GoRoute(
            path: RouteNames.profile,
            pageBuilder: (_, __) => const NoTransitionPage(
              child: _PlaceholderScreen(title: 'Profile'),
            ),
          ),
        ],
      ),
    ],
  );
});

/// Temporary placeholder for future phase screens
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title\nComing in Phase 2+',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}

class _RouterObserver extends NavigatorObserver {
  final AppLogger _logger;
  _RouterObserver(this._logger);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _logger.debug('Route pushed: ${route.settings.name}');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _logger.debug('Route popped: ${route.settings.name}');
  }
}
