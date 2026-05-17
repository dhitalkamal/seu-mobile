import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/features/auth/data/auth_repository.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/app_text_field.dart';
import 'package:sansaar_mobile/shared/widgets/primary_button.dart';

/// 3-step password reset: enter email, verify OTP, set new password.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  // step 0 = enter email, 1 = enter OTP, 2 = set new password
  int _step = 0;

  final _email = TextEditingController();
  final _otp = TextEditingController();
  final _newPass = TextEditingController();
  final _confirmPass = TextEditingController();

  bool _loading = false;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _email.dispose();
    _otp.dispose();
    _newPass.dispose();
    _confirmPass.dispose();
    super.dispose();
  }

  Future<void> _requestReset() async {
    if (_email.text.trim().isEmpty) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).requestPasswordReset(_email.text.trim());
      setState(() => _step = 1);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_otp.text.trim().isEmpty) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).verifyPasswordResetOTP(_email.text.trim(), _otp.text.trim());
      setState(() => _step = 2);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_newPass.text.isEmpty || _newPass.text != _confirmPass.text) {
      setState(() => _error = 'Passwords do not match');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).confirmPasswordReset(
        email: _email.text.trim(),
        otp: _otp.text.trim(),
        newPassword: _newPass.text,
      );
      setState(() => _success = 'Password reset successfully. You can now sign in.');
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildStep0() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Enter your email and we\'ll send you a reset code.',
          style: TextStyle(fontSize: 14, color: AppColors.textMuted, fontFamily: 'Manrope'),
        ),
        const SizedBox(height: 24),
        AppTextField(
          controller: _email,
          label: 'Email',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _requestReset(),
          autofocus: true,
        ),
        const SizedBox(height: 28),
        PrimaryButton(label: 'Send reset code', onPressed: _requestReset, loading: _loading),
      ],
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enter the code sent to ${_email.text.trim()}.',
          style: const TextStyle(fontSize: 14, color: AppColors.textMuted, fontFamily: 'Manrope'),
        ),
        const SizedBox(height: 24),
        AppTextField(
          controller: _otp,
          label: 'Reset code',
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _verifyOtp(),
          autofocus: true,
        ),
        const SizedBox(height: 28),
        PrimaryButton(label: 'Verify code', onPressed: _verifyOtp, loading: _loading),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose a new password.',
          style: TextStyle(fontSize: 14, color: AppColors.textMuted, fontFamily: 'Manrope'),
        ),
        const SizedBox(height: 24),
        AppTextField(
          controller: _newPass,
          label: 'New password',
          obscure: true,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _confirmPass,
          label: 'Confirm new password',
          obscure: true,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _resetPassword(),
        ),
        const SizedBox(height: 28),
        PrimaryButton(label: 'Reset password', onPressed: _resetPassword, loading: _loading),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reset password'),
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
              // step indicator
              Row(
                children: List.generate(3, (i) {
                  final active = i <= _step;
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                      decoration: BoxDecoration(
                        color: active ? AppColors.navy : const Color(0xFFE0DFD8),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 32),
              if (_success != null)
                Column(
                  children: [
                    const Icon(Icons.check_circle_outline, color: Colors.green, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      _success!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textMuted,
                        fontFamily: 'Manrope',
                      ),
                    ),
                    const SizedBox(height: 28),
                    PrimaryButton(
                      label: 'Back to sign in',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                )
              else ...[
                if (_step == 0) _buildStep0(),
                if (_step == 1) _buildStep1(),
                if (_step == 2) _buildStep2(),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(color: AppColors.error, fontSize: 13, fontFamily: 'Manrope'),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
