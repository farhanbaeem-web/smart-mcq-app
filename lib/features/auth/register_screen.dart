import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../shared/widgets/premium_button.dart';
import '../../shared/widgets/premium_text_field.dart';
import 'auth_service.dart';
import '../../app/routes.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    if (_pass.text.trim().length < 6) {
      setState(() {
        _loading = false;
        _error = 'Password must be at least 6 characters.';
      });
      return;
    }

    if (_pass.text != _confirm.text) {
      setState(() {
        _loading = false;
        _error = 'Passwords do not match.';
      });
      return;
    }

    try {
      await AuthService.instance.register(
        email: _email.text,
        password: _pass.text,
      );

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.authGate);
    } on Exception catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Create account ✨', style: t.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Register to save your progress and get smarter repetition.',
                style: t.bodyMedium,
              ),
              const SizedBox(height: 22),

              PremiumTextField(
                controller: _email,
                hint: 'Email',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              PremiumTextField(
                controller: _pass,
                hint: 'Password (min 6 chars)',
                isPassword: true,
              ),
              const SizedBox(height: 12),
              PremiumTextField(
                controller: _confirm,
                hint: 'Confirm password',
                isPassword: true,
              ),

              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],

              const Spacer(),

              PremiumButton(
                text: _loading ? 'Creating...' : 'Create Account',
                isLoading: _loading,
                onTap: _loading ? () {} : _register,
              ),

              const SizedBox(height: 14),

              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Already have an account? Login",
                    style: TextStyle(color: AppColors.accent2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
