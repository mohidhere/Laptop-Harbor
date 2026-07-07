import 'package:flutter/material.dart';

import '../screens/admin/admin_shell.dart';
import '../screens/authentication/forgot_password_screen.dart';
import '../screens/authentication/login_screen.dart';
import '../screens/authentication/onboarding_screen.dart';
import '../screens/authentication/signup_screen.dart';
import '../screens/authentication/splash_screen.dart';
import '../screens/user/user_shell.dart';

class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const forgot = '/forgot';
  static const userHome = '/user';
  static const admin = '/admin';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final page = switch (settings.name) {
      splash => const SplashScreen(),
      onboarding => const OnboardingScreen(),
      login => const LoginScreen(),
      signup => const SignupScreen(),
      forgot => const ForgotPasswordScreen(),
      userHome => const UserShell(),
      admin => const AdminShell(),
      _ => const SplashScreen(),
    };
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(begin: const Offset(.04, .02), end: Offset.zero).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
