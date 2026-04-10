import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/shared/utils/toast.dart';
import 'package:mobile/shared/widgets/app_text_field.dart';
import 'package:mobile/shared/widgets/auth_layout.dart';
import 'package:mobile/shared/widgets/primary_button.dart';

class MfaScreen extends ConsumerStatefulWidget {
  const MfaScreen({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<MfaScreen> createState() => _MfaScreenState();
}

class _MfaScreenState extends ConsumerState<MfaScreen> {
  final _code = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _code.text.trim();
    if (code.isEmpty) return;
    setState(() => _loading = true);
    try {
      await ref.read(authProvider.notifier).completeMfaChallenge(widget.userId, code);
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      eyebrow: 'Security check',
      title: 'Two-factor',
      titleAccent: 'authentication',
      subtitle: 'Enter the 6-digit code from your authenticator app, or an 8-character backup code.',
      showBackButton: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: _code,
            label: 'Authentication code',
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            autofocus: true,
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Verify', onPressed: _submit, loading: _loading),
        ],
      ),
    );
  }
}
