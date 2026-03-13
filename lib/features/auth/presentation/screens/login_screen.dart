import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/features/auth/presentation/providers/biometric_provider.dart';
import 'package:mobile/features/auth/presentation/widgets/google_sign_in_button.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/utils/toast.dart';
import 'package:mobile/shared/widgets/app_text_field.dart';
import 'package:mobile/shared/widgets/auth_layout.dart';
import 'package:mobile/shared/widgets/primary_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _biometricLoading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final result = await ref
          .read(authProvider.notifier)
          .login(_email.text.trim(), _password.text);
      if (!mounted) return;
      if (result.mfaRequired && result.userId != null) {
        context.push(Routes.mfa, extra: result.userId);
      }
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signInWithGoogle(String idToken) async {
    try {
      await ref.read(authProvider.notifier).googleSignIn(idToken);
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    }
  }

  Future<void> _signInWithBiometrics() async {
    setState(() => _biometricLoading = true);
    try {
      final svc = ref.read(biometricServiceProvider);
      final granted = await svc.authenticate();
      if (!mounted) return;
      if (!granted) {
        showErrorToast(
          context,
          Exception('Biometric check failed or was cancelled.'),
        );
        return;
      }
      // the stored token is already valid; re-hydrate the user profile
      await ref.read(authProvider.notifier).refreshProfile();
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _biometricLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final biometricAsync = ref.watch(biometricAvailableProvider);
    final showBiometric = biometricAsync.valueOrNull ?? false;

    return AuthLayout(
      eyebrow: 'Welcome back',
      title: 'Sign in to',
      titleAccent: 'Sansaar',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              controller: _email,
              label: 'Email',
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) => v == null || v.isEmpty
                  ? 'Enter a valid email address.'
                  : null,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _password,
              label: 'Password',
              hint: 'xxxxxxxx',
              obscure: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Password is required.' : null,
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => context.push(Routes.forgotPassword),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'Forgot password?',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                      fontFamily: 'Manrope',
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (showBiometric) ...[
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Sign in',
                      onPressed: _submit,
                      loading: _loading,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _BiometricButton(
                    key: const Key('biometric-btn'),
                    loading: _biometricLoading,
                    onTap: _signInWithBiometrics,
                  ),
                ],
              ),
            ] else
              PrimaryButton(
                label: 'Sign in',
                onPressed: _submit,
                loading: _loading,
              ),
            const SizedBox(height: 16),
            Row(
              children: const [
                Expanded(child: Divider(color: AppColors.border)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: "Manrope"),
                  ),
                ),
                Expanded(child: Divider(color: AppColors.border)),
              ],
            ),
            const SizedBox(height: 16),
            GoogleSignInButton(onSuccess: _signInWithGoogle),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'No account? ',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontFamily: 'Manrope',
                  ),
                ),
                GestureDetector(
                  onTap: () => context.push(Routes.register),
                  child: Text(
                    'Create one',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                      fontFamily: 'Manrope',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BiometricButton extends StatelessWidget {
  const _BiometricButton({
    super.key,
    required this.loading,
    required this.onTap,
  });
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.low,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: loading
            ? const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.navy,
                  ),
                ),
              )
            : const Icon(Icons.fingerprint, size: 28, color: AppColors.navy),
      ),
    );
  }
}
