import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/utils/toast.dart';
import 'package:mobile/shared/widgets/app_text_field.dart';
import 'package:mobile/shared/widgets/auth_layout.dart';
import 'package:mobile/shared/widgets/primary_button.dart';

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

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_otp.text.trim().isEmpty) return;
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).verifyEmail(widget.email, _otp.text.trim());
      if (!mounted) return;
      showSuccessToast(context, 'Email verified! Please sign in.');
      context.go(Routes.login);
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    try {
      await ref.read(authRepositoryProvider).resendOTP(widget.email);
      if (mounted) showSuccessToast(context, 'A new code has been sent to ${widget.email}.');
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      eyebrow: 'Almost there',
      title: 'Verify your',
      titleAccent: 'email',
      subtitle: 'We sent an 8-character code to\n${widget.email}',
      showBackButton: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: _otp,
            label: 'Verification code',
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _verify(),
            autofocus: true,
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Verify', onPressed: _verify, loading: _loading),
          const SizedBox(height: 16),
          Center(
            child: GestureDetector(
              onTap: _resending ? null : _resend,
              child: Text(
                _resending ? 'Sending...' : 'Resend code',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _resending ? AppColors.textHint : AppColors.navy,
                  fontFamily: 'Manrope',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
