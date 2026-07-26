import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/app_providers.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLogin = true;
  bool _loading = false;

  Future<void> _emailAuth() async {
    if (_emailController.text.isEmpty) return;
    setState(() => _loading = true);
    await ref.read(authServiceProvider).signInWithEmail(
          _emailController.text,
          _nameController.text.isEmpty ? 'User' : _nameController.text,
        );
    setState(() => _loading = false);
    if (mounted) context.go('/');
  }

  Future<void> _googleAuth() async {
    setState(() => _loading = true);
    final ok = await ref.read(authServiceProvider).signInWithGoogle();
    setState(() => _loading = false);
    if (ok && mounted) context.go('/');
  }

  Future<void> _biometric() async {
    setState(() => _loading = true);
    final ok = await ref.read(authServiceProvider).authenticateWithBiometrics();
    setState(() => _loading = false);
    if (ok && mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.lock_outline, size: 48, color: Colors.white),
              ),
              const SizedBox(height: 32),
              Text(
                _isLogin ? 'Welcome Back' : 'Create Account',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text('Sign in to sync and secure your finances', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 32),
              if (!_isLogin)
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person)),
                ),
              if (!_isLogin) const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email)),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _loading ? null : _emailAuth,
                child: _loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_isLogin ? 'Sign In' : 'Register'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _loading ? null : _googleAuth,
                icon: const Icon(Icons.g_mobiledata, size: 28),
                label: const Text('Continue with Google'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _loading ? null : _biometric,
                icon: const Icon(Icons.fingerprint),
                label: const Text('Use Biometrics'),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => setState(() => _isLogin = !_isLogin),
                child: Text(_isLogin ? 'Don\'t have an account? Register' : 'Already have an account? Sign In'),
              ),
              TextButton(
                onPressed: () => context.go('/'),
                child: const Text('Continue without account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
