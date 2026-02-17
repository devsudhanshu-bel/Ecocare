import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/onboarding_provider.dart';
import '../../presentation/blocs/auth/auth_state.dart';
import '../../presentation/screens/login_screen.dart';
import '../../presentation/screens/signup_screen.dart';
import '../../presentation/screens/dashboard_screen.dart';
import '../../presentation/screens/forgot_password_screen.dart';
import '../../presentation/screens/verify_otp_screen.dart';
import '../../presentation/screens/reset_password_screen.dart';

import '../../presentation/screens/settings_screen.dart';
import '../../presentation/screens/profile_edit_screen.dart';
import '../../presentation/screens/notification_screen.dart';
import '../../presentation/screens/history_screen.dart';
import '../../presentation/screens/welcome_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    redirect: (context, state) {
      final authValue = authState.valueOrNull;
      final hasSeenOnboarding = ref.watch(onboardingProvider);

      if (authValue == null) return null; // Still loading

      final isAuth = authValue is Authenticated;

      const publicRoutes = [
        '/login',
        '/signup',
        '/forgot-password',
        '/verify-otp',
        '/reset-password',
        '/welcome'
      ];
      final isPublicRoute = publicRoutes.contains(state.matchedLocation);

      // Onboarding First
      if (!hasSeenOnboarding.seenWelcome &&
          state.matchedLocation != '/welcome') {
        return '/welcome';
      }

      if (!isAuth && !isPublicRoute) return '/signup';
      if (isAuth &&
          (state.matchedLocation == '/login' ||
              state.matchedLocation == '/signup' ||
              state.matchedLocation == '/welcome')) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/profile-edit',
        builder: (context, state) => const ProfileEditScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final email = state.extra as String;
          return VerifyOtpScreen(email: email);
        },
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          return ResetPasswordScreen(
            email: data['email'] as String,
            otp: data['otp'] as String,
          );
        },
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => HistoryScreen(onBack: () => context.pop()),
      ),
    ],
  );
});
