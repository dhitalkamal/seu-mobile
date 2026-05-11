import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/utils/toast.dart';
import 'package:mobile/shared/widgets/app_text_field.dart';
import 'package:mobile/shared/widgets/auth_layout.dart';
import 'package:mobile/shared/widgets/primary_button.dart';

/// 3-step password reset: enter email, verify OTP, set new password.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  int _step = 0;

  final _email = TextEditingController();
  final _otp = TextEditingController();
  final _newPass = TextEditingController();
  final _confirmPass = TextEditingController();

  bool _loading = false;
  bool _done = false;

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
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).requestPasswordReset(_email.text.trim());
      setState(() => _step = 1);
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_otp.text.trim().isEmpty) return;
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).verifyPasswordResetOTP(_email.text.trim(), _otp.text.trim());
      setState(() => _step = 2);
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_newPass.text.isEmpty || _newPass.text != _confirmPass.text) {
      showErrorToast(context, Exception('Passwords do not match'));
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).confirmPasswordReset(
        email: _email.text.trim(),
        otp: _otp.text.trim(),
        newPassword: _newPass.text,
      );
      setState(() => _done = true);
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildStepContent() {
    if (_done) {
      return Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.success.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, size: 32, color: AppColors.success),
          ),
          const SizedBox(height: 20),
          Text(
            'All set!',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your password has been reset.\nSign in with your new credentials.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary, fontFamily: 'Manrope', height: 1.5),
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Back to sign in', onPressed: () => Navigator.pop(context)),
        ],
      );
    }

    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Enter your email and we'll send you a reset code.",
              style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary, fontFamily: 'Manrope'),
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _email,
              label: 'Email',
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _requestReset(),
              autofocus: true,
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Send reset code', onPressed: _requestReset, loading: _loading),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the code sent to ${_email.text.trim()}.',
              style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary, fontFamily: 'Manrope'),
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _otp,
              label: 'Reset code',
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _verifyOtp(),
              autofocus: true,
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Verify code', onPressed: _verifyOtp, loading: _loading),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose a new password.',
              style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary, fontFamily: 'Manrope'),
            ),
            const SizedBox(height: 20),
            AppTextField(controller: _newPass, label: 'New password', hint: '••••••••', obscure: true, textInputAction: TextInputAction.next),
            const SizedBox(height: 14),
            AppTextField(controller: _confirmPass, label: 'Confirm password', hint: '••••••••', obscure: true, textInputAction: TextInputAction.done, onFieldSubmitted: (_) => _resetPassword()),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Reset password', onPressed: _resetPassword, loading: _loading),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      eyebrow: 'Step ${_step + 1} of 3',
      title: 'Reset your',
      titleAccent: 'password',
      showBackButton: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // step indicator
          Row(
            children: List.generate(3, (i) {
              final active = i <= _step;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 3,
                  margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: _done ? AppColors.success : active ? AppColors.navy : AppColors.borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          _buildStepContent(),
        ],
      ),
    );
  }
}
