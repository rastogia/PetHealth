import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pet_health/core/config/app_config.dart';
import 'package:pet_health/core/constants/app_strings.dart';
import 'package:pet_health/core/theme/app_colors.dart';
import 'package:pet_health/data/providers/app_providers.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  bool _loading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    setState(() => _loading = true);
    try {
      if (AppConfig.isSupabaseConfigured && !_otpSent) {
        final phone = _phoneController.text.trim();
        if (phone.isEmpty) return;
        await ref.read(authProvider.notifier).signInWithPhone(phone);
        setState(() => _otpSent = true);
      } else if (AppConfig.isSupabaseConfigured && _otpSent) {
        await ref.read(authProvider.notifier).verifyOtp(
              _phoneController.text.trim(),
              _otpController.text.trim(),
            );
        if (mounted) context.go('/');
      } else {
        await ref.read(authProvider.notifier).signInLocal();
        if (mounted) context.go('/');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final useOtp = AppConfig.isSupabaseConfigured;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Icon(Icons.pets, size: 64, color: AppColors.terracotta),
              const SizedBox(height: 24),
              Text(AppStrings.appName, style: theme.textTheme.displayLarge),
              const SizedBox(height: 8),
              Text(AppStrings.tagline, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 48),
              if (useOtp) ...[
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    hintText: '+91 98765 43210',
                    prefixIcon: Icon(Icons.phone),
                  ),
                  enabled: !_otpSent,
                ),
                if (_otpSent) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'OTP code',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),
                ],
              ] else ...[
                Text(
                  'Your records are stored locally on this device. '
                  'Configure Supabase in .env for cloud backup and phone login.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading ? null : _continue,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(useOtp
                          ? (_otpSent ? 'Verify OTP' : 'Send OTP')
                          : 'Get started'),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
