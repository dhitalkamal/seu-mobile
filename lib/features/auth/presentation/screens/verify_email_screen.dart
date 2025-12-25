import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/features/auth/data/auth_repository.dart';
import 'package:sansaar_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/app_text_field.dart';
import 'package:sansaar_mobile/shared/widgets/primary_button.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _otp = TextEditingController();
  bool _loading = false;
  bool _resending = false;
  String? _error;
  String? _successMsg;

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_otp.text.trim().isEmpty) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).verifyEmail(widget.email, _otp.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email verified! Please sign in.')),
      );
      context.go(Routes.login);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() { _resending = true; _error = null; _successMsg = null; });
    try {
      await ref.read(authRepositoryProvider).resendOTP(widget.email);
      if (mounted) setState(() => _successMsg = 'A new code has been sent to ${widget.email}.');
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Verify email'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'We sent a 8-character code to\n${widget.email}',
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textMuted,
                  fontFamily: 'Manrope',
                ),
              ),
              const SizedBox(height: 32),
              AppTextField(
                controller: _otp,
                label: 'Verification code',
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _verify(),
                autofocus: true,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(color: AppColors.error, fontSize: 13, fontFamily: 'Manrope'),
                ),
              ],
              if (_successMsg != null) ...[
                const SizedBox(height: 12),
                Text(
                  _successMsg!,
                  style: const TextStyle(color: Colors.green, fontSize: 13, fontFamily: 'Manrope'),
                ),
              ],
              const SizedBox(height: 28),
              PrimaryButton(label: 'Verify', onPressed: _verify, loading: _loading),
              const SizedBox(height: 20),
              Center(
                child: TextButton(
                  onPressed: _resending ? null : _resend,
                  child: Text(
                    _resending ? 'Sending...' : 'Resend code',
                    style: const TextStyle(color: AppColors.navy, fontFamily: 'Manrope'),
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
