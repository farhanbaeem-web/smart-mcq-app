import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/premium_button.dart';
import '../../app/routes.dart';
import '../auth/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Account', style: t.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Manage your account, open admin dashboard, or sign out.',
                style: t.bodyMedium,
              ),
              const SizedBox(height: 16),

              // User info card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Signed in as', style: t.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      user?.email ?? 'Unknown',
                      style: t.bodyMedium?.copyWith(
                        color: AppColors.textPrimary.withOpacity(0.92),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // ✅ Admin button (secured by AdminGate)
              PremiumButton(
                text: 'Open Admin Dashboard',
                onTap: () => Navigator.pushNamed(context, AppRoutes.adminGate),
              ),

              const SizedBox(height: 12),

              // Logout
              PremiumButton(
                text: 'Logout',
                onTap: () async {
                  await AuthService.instance.signOut();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, AppRoutes.login);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
