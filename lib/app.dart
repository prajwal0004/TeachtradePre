import 'package:flutter/material.dart';

import 'pages/dashboard_page.dart';
import 'pages/forgotpassowrd_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/signin_page.dart';
import 'pages/signup_page.dart';
import 'pages/splash_page.dart';

/// Route names used with [Navigator].
abstract final class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String signIn = '/signin';
  static const String signUp = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String dashboard = '/dashboard';
}

class TeachTradeApp extends StatelessWidget {
  const TeachTradeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Teach Trade',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      initialRoute: AppRoutes.splash,
      onGenerateRoute: _onGenerateRoute,
    );
  }

  // Navigation

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _fadeRoute(
          settings,
          (context) => SplashPage(
            onFinished: () =>
                Navigator.of(context)
                    .pushReplacementNamed(AppRoutes.onboarding),
          ),
        );

      case AppRoutes.onboarding:
        return _fadeRoute(
          settings,
          (context) => OnboardingPage(
            onFinished: () =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.signIn),
          ),
        );

      case AppRoutes.signIn:
        return _fadeRoute(
          settings,
          (context) => SignInPage(
            onBack: () => Navigator.of(context).maybePop(),
            onSignUp: () => Navigator.of(context).pushNamed(AppRoutes.signUp),
            onForgotPassword: () =>
                Navigator.of(context).pushNamed(AppRoutes.forgotPassword),
            onSignedIn: () => _goToDashboard(context),
          ),
        );

      case AppRoutes.signUp:
        return _fadeRoute(
          settings,
          (context) => SignUpPage(
            onBack: () => Navigator.of(context).pop(),
            onSignIn: () => Navigator.of(context).pop(),
            onSignedUp: () => _goToDashboard(context),
          ),
        );

      case AppRoutes.forgotPassword:
        return _fadeRoute(
          settings,
          (context) => ForgotPasswordPage(
            onBack: () => Navigator.of(context).pop(),
            onCodeSent: (email) {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.of(context).pop();
              messenger.showSnackBar(
                SnackBar(content: Text('Reset code sent to $email')),
              );
            },
          ),
        );

      case AppRoutes.dashboard:
        return _fadeRoute(settings, (_) => const DashboardPage());
    }
    return null;
  }

  /// Clears the auth screens from the stack so back can't return to them.
  void _goToDashboard(BuildContext context) {
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.dashboard, (route) => false);
  }

  PageRoute<T> _fadeRoute<T>(RouteSettings settings, WidgetBuilder builder) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 450),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        );
      },
    );
  }

  // Theme

  ThemeData _buildTheme() {
    const scheme = ColorScheme.light(
      primary: Color(0xFF152B3F), // navy: buttons, logo tile
      onPrimary: Colors.white,
      primaryContainer: Color(0xFF72F6E0), // mint: swap badge, accent bars
      onPrimaryContainer: Color(0xFF006B5E),
      primaryFixedDim: Color(0xFF4FDBC6), // teal: logo arrow, progress fills
      secondary: Color(0xFF006B5E), // deep teal: "Trade", shield, check
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFD0FBF5), // pale mint: check badge
      onSecondaryContainer: Color(0xFF006B5E),
      tertiaryContainer: Color(0xFFCFE4FF), // pale blue dot on video card
      surface: Color(0xFFF9FAFB), // page background
      onSurface: Color(0xFF0A1B2B), // headlines
      onSurfaceVariant: Color(0xFF4B5563), // body copy
      surfaceContainerLowest: Colors.white, // cards
      surfaceContainer: Color(0xFFF3F4F6), // chips, pills, soft discs
      surfaceContainerHigh: Color(0xFFE9EAEC), // progress tracks, grey bars
      outline: Color(0xFFD1D5DB), // inactive dots, dashed ring
      outlineVariant: Color(0xFFE5E7EB), // card borders
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,

      fontFamily: 'Inter',
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
