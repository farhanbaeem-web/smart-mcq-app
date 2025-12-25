import 'package:flutter/material.dart';
import '../../app/routes.dart';
import 'auth_service.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  void _go(BuildContext context, String route) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      Navigator.pushReplacementNamed(context, route);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthService.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 1) Still checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2) Logged in -> go Home
        if (snapshot.hasData) {
          _go(context, AppRoutes.home);
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 3) Not logged in -> go Login
        _go(context, AppRoutes.login);
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
