import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/mode/app_mode_provider.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:mobile/features/registration/presentation/providers/registration_provider.dart';
import 'package:mobile/features/saved/presentation/providers/saved_events_provider.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/app_text_field.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:mobile/shared/widgets/loading_widget.dart';
import 'package:mobile/shared/widgets/primary_button.dart';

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
          final initials = '${user.firstName.isNotEmpty ? user.firstName[0] : ''}${user.lastName.isNotEmpty ? user.lastName[0] : ''}'.toUpperCase();
          final joinDate = DateTime.tryParse(user.dateJoined);
          final memberSince = joinDate != null ? DateFormat("MMM ''yy").format(joinDate).toUpperCase() : '';

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              // Hero header
              Container(
                padding: EdgeInsets.fromLTRB(22, MediaQuery.of(context).padding.top + 16, 22, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.deep, AppColors.navy],
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // avatar circle
                        Container(
                          width: 64, height: 64,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(30),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withAlpha(60), width: 2),
                          ),
                          child: Center(
                            child: Text(initials, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.5)),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.4)),
                              const SizedBox(height: 3),
                              Text(user.email, style: const TextStyle(fontSize: 12, color: Colors.white54)),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [AppColors.deep, AppColors.navy]),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: Colors.white.withAlpha(40)),
                                ),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  const Icon(Icons.circle, size: 6, color: AppColors.gold),
                                  const SizedBox(width: 5),
                                  Text('ATTENDEE - MEMBER SINCE $memberSince',
                                      style: const TextStyle(fontFamily: 'monospace', fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: Colors.white)),
                                ]),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.settings_outlined, color: Colors.white54, size: 22),
                          onPressed: () => context.push(Routes.account),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    // stats card with real registration counts
                    Consumer(
                      builder: (ctx, cref, _) {
                        final regsAsync = cref.watch(myRegistrationsProvider);
                        final regs = regsAsync.valueOrNull ?? [];
                        final attended = regs.where((r) => r.status == 'checked_in').length;
                        final upcoming = regs.where((r) => r.status == 'confirmed' || r.status == 'pending').length;
                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              _StatCell(value: '$attended', label: 'ATTENDED'),
                              const _StatDivider(),
                              _StatCell(value: '$upcoming', label: 'UPCOMING'),
                              const _StatDivider(),
                              _StatCell(value: '${cref.watch(savedEventsProvider).valueOrNull?.length ?? 0}', label: 'FOLLOWING'),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Menu sections
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Consumer(
                      builder: (ctx, cref, _) {
                        final unread = cref.watch(unreadCountProvider).valueOrNull ?? 0;
                        final regs = cref.watch(myRegistrationsProvider).valueOrNull ?? [];
                        final ticketCount = regs.where((r) => r.status == 'confirmed' || r.status == 'pending').length;
                        final savedCount = cref.watch(savedEventsProvider).valueOrNull?.length ?? 0;
                        return Column(
                          children: [
                            _MenuSection(items: [
                              _MenuRow(icon: Icons.person_outline, label: 'Edit profile', onTap: () => _showEditProfileSheet(context, ref)),
                              _MenuRow(icon: Icons.notifications_outlined, label: 'Notifications', badge: unread > 0 ? '$unread' : null, onTap: () => context.push(Routes.notifications)),
                              _MenuRow(icon: Icons.confirmation_number_outlined, label: 'My tickets', badge: ticketCount > 0 ? '$ticketCount' : null, onTap: () => context.go(Routes.tickets)),
                            ]),
                            const SizedBox(height: 14),
                            _MenuSection(items: [
                              _MenuRow(icon: Icons.favorite_border, label: 'Following', onTap: () => context.push(Routes.following)),
                              _MenuRow(icon: Icons.bookmark_outline, label: 'Saved', badge: savedCount > 0 ? '$savedCount' : null, onTap: () => context.go(Routes.saved)),
                            ]),
                            const SizedBox(height: 14),
                            _MenuSection(items: [
                              _MenuRow(
                                icon: Icons.shield_outlined,
                                label: 'Security & 2FA',
                                trailingText: user.mfaEnabled ? 'ON' : null,
                                trailingColor: AppColors.success,
                                onTap: () => context.push(Routes.account),
                              ),
                              _MenuRow(icon: Icons.lock_outline, label: 'Change password', onTap: () => _showChangePasswordSheet(context, ref)),
                              _MenuRow(icon: Icons.credit_card_outlined, label: 'Payment methods', onTap: () => _showInfoToast(context, 'Payment methods coming soon')),
                              _MenuRow(icon: Icons.language_outlined, label: 'English (UK)', onTap: () => _showInfoToast(context, 'Language settings coming soon')),
                            ]),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    // mode toggle
                    _ModeToggleCard(ref: ref),
                    const SizedBox(height: 14),
                    _MenuSection(items: [
                      _MenuRow(
                        icon: Icons.logout,
                        label: 'Sign out',
                        labelColor: AppColors.coral,
                        iconColor: AppColors.coral,
                        showChevron: false,
                        onTap: () async {
                          await ref.read(authProvider.notifier).logout();
                          if (context.mounted) context.go(Routes.login);
                        },
                      ),
                    ]),
                    const SizedBox(height: 40),
                  ],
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
      builder: (_) => _ChangePasswordSheet(parentRef: ref),
    );
  }

  /// Shows the edit-profile bottom sheet pre-filled with current user data.
  void _showEditProfileSheet(BuildContext context, WidgetRef ref) {
    final user = ref.read(authProvider).valueOrNull;
    if (user == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditProfileSheet(
        parentRef: ref,
        initialFirstName: user.firstName,
        initialLastName: user.lastName,
        initialPhone: user.phone ?? '',
        initialBio: user.bio ?? '',
        initialAvatarUrl: user.avatarUrl ?? '',
      ),
    );
  }

  /// Shows a neutral info snackbar (not an error, not a success).
  void _showInfoToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, fontFamily: "Manrope"),
          ),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          duration: const Duration(seconds: 3),
        ),
      );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.value, required this.label});
  final String value, label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: AppColors.textPrimary)),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(fontFamily: 'monospace', fontSize: 9.5, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: AppColors.textMuted)),
      ]),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: AppColors.borderColor);
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.items});
  final List<_MenuRow> items;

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
            if (i < items.length - 1) const Divider(height: 1, indent: 52, color: AppColors.borderColor),
          ],
        )),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.badgeWidget,
    this.trailingText,
    this.trailingColor,
    this.labelColor,
    this.iconColor,
    this.showChevron = true,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge, trailingText;
  final Color? trailingColor, labelColor, iconColor;
  final Widget? badgeWidget;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor ?? AppColors.navy),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: labelColor ?? AppColors.textPrimary)),
            ),
            if (badgeWidget != null) badgeWidget!
            else if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(999)),
                child: Text(badge!, style: const TextStyle(fontFamily: 'monospace', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
              )
            else if (trailingText != null)
              Text(trailingText!, style: TextStyle(fontFamily: 'monospace', fontSize: 12, fontWeight: FontWeight.w700, color: trailingColor ?? AppColors.textMuted)),
            if (showChevron) ...[
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModeToggleCard extends StatelessWidget {
  const _ModeToggleCard({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(appModeProvider).valueOrNull ?? AppMode.attendee;
    final isVol = mode == AppMode.volunteer;

    return GestureDetector(
      onTap: () {
        final next = isVol ? AppMode.attendee : AppMode.volunteer;
        ref.read(appModeProvider.notifier).setMode(next);
        context.go(next == AppMode.volunteer ? Routes.volunteerHome : Routes.home);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isVol ? const LinearGradient(colors: [AppColors.deep, AppColors.navy]) : null,
          color: isVol ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isVol ? Colors.transparent : AppColors.borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: isVol ? Colors.white.withAlpha(24) : AppColors.lavender,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(isVol ? Icons.explore_outlined : Icons.volunteer_activism_outlined, size: 18,
                  color: isVol ? Colors.white : AppColors.navy),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isVol ? 'Switch to Attendee mode' : 'Switch to Volunteer mode',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: isVol ? Colors.white : AppColors.textPrimary)),
                  const SizedBox(height: 2),
                  Text(isVol ? 'Browse events and register' : 'View your shifts and certifications',
                      style: TextStyle(fontSize: 11.5, color: isVol ? Colors.white60 : AppColors.textMuted)),
                ],
              ),
            ),
            Icon(Icons.swap_horiz, size: 20, color: isVol ? Colors.white54 : AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

// Change password bottom sheet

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
  void dispose() { _current.dispose(); _newPass.dispose(); _confirm.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (_newPass.text != _confirm.text) { setState(() => _error = 'Passwords do not match'); return; }
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).changePassword(current: _current.text, newPass: _newPass.text);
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
      decoration: const BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 32),
      child: _done
          ? Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.check_circle_outline, color: AppColors.success, size: 48),
              const SizedBox(height: 12),
              const Display('Password updated.', size: 20),
              const SizedBox(height: 20),
              PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context)),
            ])
          : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Display('Change password', size: 22),
              const SizedBox(height: 20),
              AppTextField(controller: _current, label: 'Current password', obscure: true, textInputAction: TextInputAction.next),
              const SizedBox(height: 12),
              AppTextField(controller: _newPass, label: 'New password', obscure: true, textInputAction: TextInputAction.next),
              const SizedBox(height: 12),
              AppTextField(controller: _confirm, label: 'Confirm new password', obscure: true, textInputAction: TextInputAction.done, onFieldSubmitted: (_) => _submit()),
              if (_error != null) ...[const SizedBox(height: 10), Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13))],
              const SizedBox(height: 20),
              PrimaryButton(label: 'Update password', onPressed: _submit, loading: _loading),
            ]),
    );
  }
}

// Edit profile bottom sheet

class _EditProfileSheet extends ConsumerStatefulWidget {
  const _EditProfileSheet({
    required this.parentRef,
    required this.initialFirstName,
    required this.initialLastName,
    required this.initialPhone,
    required this.initialBio,
    required this.initialAvatarUrl,
  });

  final WidgetRef parentRef;
  final String initialFirstName;
  final String initialLastName;
  final String initialPhone;
  final String initialBio;
  final String initialAvatarUrl;

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _phone;
  late final TextEditingController _bio;
  late final TextEditingController _avatarUrl;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _firstName = TextEditingController(text: widget.initialFirstName);
    _lastName = TextEditingController(text: widget.initialLastName);
    _phone = TextEditingController(text: widget.initialPhone);
    _bio = TextEditingController(text: widget.initialBio);
    _avatarUrl = TextEditingController(text: widget.initialAvatarUrl);
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _bio.dispose();
    _avatarUrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).updateProfile(
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        phone: _phone.text.trim().isNotEmpty ? _phone.text.trim() : null,
        bio: _bio.text.trim().isNotEmpty ? _bio.text.trim() : null,
        avatarUrl: _avatarUrl.text.trim().isNotEmpty ? _avatarUrl.text.trim() : null,
      );
      await widget.parentRef.read(authProvider.notifier).refreshProfile();
      if (mounted) Navigator.pop(context);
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
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Display('Edit profile', size: 22),
            const SizedBox(height: 20),
            AppTextField(
              controller: _firstName,
              label: 'First name',
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _lastName,
              label: 'Last name',
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _phone,
              label: 'Phone',
              hint: '+977 9800000000',
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _bio,
              label: 'Bio',
              hint: 'Tell us about yourself...',
              maxLines: 3,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _avatarUrl,
              label: 'Avatar URL',
              hint: 'https://example.com/photo.jpg',
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13)),
            ],
            const SizedBox(height: 20),
            PrimaryButton(label: 'Save changes', onPressed: _submit, loading: _loading),
          ],
        ),
      ),
    );
  }
}
