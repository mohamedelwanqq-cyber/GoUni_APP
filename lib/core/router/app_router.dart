import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/complete_profile_screen.dart';
import '../../features/auth/loading_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/set_password_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/auth/verification_code_screen.dart';
import '../../features/payments/payments_screen.dart';
import '../../gouni_screens.dart' show AdminScreen;
import '../../features/home/main_screen.dart' show MainScreen;
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyCode,
        builder: (_, state) {
          final email = state.extra as String? ?? '';
          return VerificationCodeScreen(email: email);
        },
      ),
      GoRoute(
        path: AppRoutes.completeProfile,
        builder: (_, state) {
          final extra = state.extra;
          final phone = extra is Map ? extra['phoneE164']?.toString() ?? '' : '';
          return CompleteProfileScreen(phoneE164: phone);
        },
      ),
      GoRoute(
        path: AppRoutes.setPassword,
        builder: (_, __) => const SetPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.loading,
        builder: (_, __) => const LoadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.student,
        builder: (_, state) {
          final userData = state.extra as Map<String, dynamic>?;
          if (userData == null) return const LoadingScreen();
          return MainScreen(userData: userData);
        },
      ),
      GoRoute(
        path: AppRoutes.admin,
        builder: (_, __) => const AdminScreen(),
      ),
      GoRoute(
        path: AppRoutes.payments,
        builder: (_, __) => const PaymentsScreen(),
      ),
    ],
  );
});
