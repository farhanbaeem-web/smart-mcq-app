import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'routes.dart';

class SmartMCQApp extends StatelessWidget {
  const SmartMCQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart MCQ',
      theme: AppTheme.lightTheme,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      initialRoute: AppRoutes.splash,
    );
  }
}
