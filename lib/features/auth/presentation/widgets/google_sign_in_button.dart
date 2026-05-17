import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sansaar_mobile/core/env/env.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';

/// Tappable Google sign-in button that returns a server auth code / ID token.
class GoogleSignInButton extends StatefulWidget {
  const GoogleSignInButton({super.key, required this.onSuccess});

  final void Function(String idToken) onSuccess;

  @override
  State<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<GoogleSignInButton> {
  bool _loading = false;

  Future<void> _signIn() async {
    setState(() => _loading = true);
    try {
      final gsi = GoogleSignIn(serverClientId: Env.googleClientId);
      final account = await gsi.signIn();
      if (account == null) return;

      final auth = await account.authentication;
      final idToken = auth.idToken;
      if (idToken == null) throw Exception('Google sign-in failed: no ID token');

      widget.onSuccess(idToken);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: _loading ? null : _signIn,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFDEDEDE)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        icon: _loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.navy),
              )
            : Image.asset('assets/google_logo.png', width: 18, height: 18, errorBuilder: (_, __, ___) {
                return const Icon(Icons.g_mobiledata, size: 22, color: Colors.red);
              }),
        label: const Text(
          'Continue with Google',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            fontFamily: 'Manrope',
          ),
        ),
      ),
    );
  }
}
