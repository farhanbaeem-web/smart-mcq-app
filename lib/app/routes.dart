import 'package:flutter/material.dart';

import '../features/splash/splash_screen.dart';
import '../features/auth/auth_gate.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';

import '../features/home/home_shell.dart';
import '../features/practice/practice_screen.dart';

// Admin
import '../features/admin/admin_gate.dart';
import '../features/admin/admin_dashboard.dart';
import '../features/admin/mcq_form_screen.dart';
import '../features/admin/admin_analytics_screen.dart';
import '../features/admin/admin_import_screen.dart';
import '../features/admin/admin_user_performance_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String authGate = '/auth-gate';
  static const String login = '/login';
  static const String register = '/register';

  static const String home = '/home';
  static const String practice = '/practice';

  // Admin routes
  static const String adminGate = '/admin-gate';
  static const String admin = '/admin';
  static const String adminAdd = '/admin/add';
  static const String adminEdit = '/admin/edit';
  static const String adminAnalytics = '/admin/analytics';
  static const String adminImport = '/admin/import';
  static const String adminUsers = '/admin/users';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case authGate:
        return MaterialPageRoute(builder: (_) => const AuthGate());

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      case home:
        return MaterialPageRoute(builder: (_) => const HomeShell());

      case practice:
        return MaterialPageRoute(builder: (_) => const PracticeScreen());

      // Admin
      case adminGate:
        return MaterialPageRoute(builder: (_) => const AdminGate());

      case admin:
        return MaterialPageRoute(builder: (_) => const AdminDashboard());

      case adminAdd:
        return MaterialPageRoute(builder: (_) => const McqFormScreen());

      case adminEdit:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => McqFormScreen(
            mcqId: args?['mcqId'] as String?,
            initialData: args?['data'] as Map<dynamic, dynamic>?,
          ),
        );

      case adminAnalytics:
        return MaterialPageRoute(builder: (_) => const AdminAnalyticsScreen());

      case adminImport:
        return MaterialPageRoute(builder: (_) => const AdminImportScreen());

      case adminUsers:
        return MaterialPageRoute(
          builder: (_) => const AdminUserPerformanceScreen(),
        );

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Route not found'))),
        );
    }
  }
}
