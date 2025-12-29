import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sansaar_mobile/core/mode/app_mode_provider.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/features/auth/data/auth_repository.dart';
import 'package:sansaar_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/app_text_field.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/loading_widget.dart';
import 'package:sansaar_mobile/shared/widgets/primary_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: authAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (user) {
          if (user == null) return const SizedBox.shrink();

          final initials = [user.firstName, user.lastName]
              .where((s) => s.isNotEmpty)
              .map((s) => s[0].toUpperCase())
              .join();

          return CustomScrollView(
            slivers: [
              // hero header
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 56, 16, 0),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.deep, AppColors.navy],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.deep.withAlpha(60),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // avatar
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(20),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white24, width: 1.5),
                            ),
                            child: Center(
                              child: Text(
                                initials.isEmpty ? '?' : initials,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const MonoLabel(
                                  '● ATTENDEE',
                                  size: 9.5,
                                  color: AppColors.gold,
                                  tracking: 1.2,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user.fullName,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user.email,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      if (!user.isEmailVerified) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.coral.withAlpha(40),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_outlined, size: 14, color: AppColors.coral),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Email not verified — some features are restricted.',
                                  style: TextStyle(fontSize: 12, color: AppColors.coral),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // stats row
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _StatChip(label: 'Events', value: '0'),
                          const SizedBox(width: 8),
                          _StatChip(label: 'Saved', value: '0'),
                          const SizedBox(width: 8),
                          _StatChip(
                            label: '2FA',
                            value: user.mfaEnabled ? 'ON' : 'OFF',
                            valueColor: user.mfaEnabled ? AppColors.success : AppColors.coral,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // menu sections
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('ACCOUNT', color: AppColors.textMuted, dot: false),
                      const SizedBox(height: 10),
                      _MenuGroup(
                        items: [
                          _MenuItem(
                            icon: Icons.lock_outline,
                            label: 'Change password',
                            onTap: () => _showChangePasswordSheet(context, ref),
                          ),
                          _MenuItem(
                            icon: user.mfaEnabled ? Icons.security : Icons.security_outlined,
                            label: 'Two-factor authentication',
                            trailing: user.mfaEnabled
                                ? const SeuPill('ENABLED', bg: AppColors.mint, color: Color(0xFF166534), small: true)
                                : const SeuPill('OFF', bg: AppColors.softCoral, color: AppColors.coral, small: true),
                            onTap: () {},
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Eyebrow('MODE', color: AppColors.textMuted, dot: false),
                      const SizedBox(height: 10),
                      _ModeToggleCard(ref: ref),
                      const SizedBox(height: 30),
                      PrimaryButton(
                        label: 'Sign out',
                        color: AppColors.coral,
                        onPressed: () async {
                          await ref.read(authProvider.notifier).logout();
                          if (context.mounted) context.go(Routes.login);
                        },
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showChangePasswordSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ChangePasswordSheet(parentRef: ref),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value, this.valueColor = Colors.white});
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: valueColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: Colors.white38,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.items});
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: List.generate(items.length, (i) => Column(
          children: [
            items[i],
            if (i < items.length - 1)
              const Divider(height: 1, indent: 52, color: AppColors.borderColor),
          ],
        )),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.low,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 17, color: AppColors.navy),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            trailing ?? const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

// ── Change password bottom sheet
class _ChangePasswordSheet extends ConsumerStatefulWidget {
  const _ChangePasswordSheet({required this.parentRef});
  final WidgetRef parentRef;

  @override
  ConsumerState<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<_ChangePasswordSheet> {
  final _current = TextEditingController();
  final _newPass = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _done = false;

  @override
  void dispose() {
    _current.dispose();
    _newPass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_newPass.text != _confirm.text) {
      setState(() => _error = 'Passwords do not match');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).changePassword(
        current: _current.text,
        newPass: _newPass.text,
      );
      setState(() => _done = true);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: _done
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_outline, color: AppColors.success, size: 48),
                const SizedBox(height: 12),
                const Display('Password updated.', size: 20),
                const SizedBox(height: 20),
                PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context)),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Display('Change password', size: 22),
                const SizedBox(height: 20),
                AppTextField(
                  controller: _current,
                  label: 'Current password',
                  obscure: true,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _newPass,
                  label: 'New password',
                  obscure: true,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _confirm,
                  label: 'Confirm new password',
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13)),
                ],
                const SizedBox(height: 20),
                PrimaryButton(label: 'Update password', onPressed: _submit, loading: _loading),
              ],
            ),
    );
  }
}

/// Volunteer / Attendee mode toggle card shown in Profile.
class _ModeToggleCard extends StatelessWidget {
  const _ModeToggleCard({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(appModeProvider);
    final isVolunteer = mode == AppMode.volunteer;

    return GestureDetector(
      onTap: () {
        final next = isVolunteer ? AppMode.attendee : AppMode.volunteer;
        ref.read(appModeProvider.notifier).state = next;
        context.go(next == AppMode.volunteer ? Routes.volunteerHome : Routes.home);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isVolunteer
              ? const LinearGradient(colors: [AppColors.deep, AppColors.navy])
              : null,
          color: isVolunteer ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isVolunteer ? Colors.transparent : AppColors.borderColor,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isVolunteer ? Colors.white.withAlpha(24) : AppColors.lavender,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                isVolunteer ? Icons.explore_outlined : Icons.volunteer_activism_outlined,
                size: 20,
                color: isVolunteer ? Colors.white : AppColors.navy,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isVolunteer ? 'Switch to Attendee mode' : 'Switch to Volunteer mode',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isVolunteer ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isVolunteer
                        ? 'Browse events and register as an attendee'
                        : 'View your shifts, scanner and certifications',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isVolunteer ? Colors.white60 : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.swap_horiz,
              size: 20,
              color: isVolunteer ? Colors.white54 : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
