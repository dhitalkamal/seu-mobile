import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/features/registration/data/registration_repository.dart';
import 'package:sansaar_mobile/features/registration/domain/models/registration.dart';
import 'package:sansaar_mobile/features/registration/presentation/providers/registration_provider.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/app_error_widget.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/loading_widget.dart';
import 'package:sansaar_mobile/shared/widgets/primary_button.dart';

class TicketsScreen extends ConsumerWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registrationsAsync = ref.watch(myRegistrationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: registrationsAsync.when(
          loading: () => const LoadingWidget(),
          error: (e, _) => AppErrorWidget(
            message: e.toString().replaceFirst('Exception: ', ''),
            onRetry: () => ref.invalidate(myRegistrationsProvider),
          ),
          data: (registrations) {
            final active = registrations
                .where((r) => r.status == 'confirmed' || r.status == 'pending')
                .toList();
            final waitlisted =
                registrations.where((r) => r.status == 'waitlisted').toList();

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        const Expanded(child: Display('My tickets', size: 28)),
                        MonoLabel(
                          '${active.length} ACTIVE',
                          color: AppColors.textMuted,
                          size: 11,
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(22, 4, 22, 0),
                    child: SerifItalic(
                      'Tap any ticket to show the QR full screen.',
                      size: 14,
                    ),
                  ),
                ),

                // tab counts
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.low,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _TabChip(
                              label: 'Active · ${active.length}', active: true),
                          _TabChip(
                              label: 'Waitlist · ${waitlisted.length}'),
                          const _TabChip(label: 'Cancelled'),
                        ],
                      ),
                    ),
                  ),
                ),

                if (active.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: SerifItalic(
                        'No tickets yet.\nRegister for an event to see it here.',
                        size: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _TicketCard(
                              registration: active[i], featured: i == 0),
                        ),
                        childCount: active.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({required this.label, this.active = false});
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: active
              ? [
                  BoxShadow(
                      color: Colors.black.withAlpha(20),
                      blurRadius: 3,
                      offset: const Offset(0, 1))
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight:
                active ? FontWeight.w700 : FontWeight.w600,
            color:
                active ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

/// Ticket card using real registration data and registration_code for QR.
class _TicketCard extends ConsumerWidget {
  const _TicketCard({required this.registration, this.featured = false});

  final Registration registration;
  final bool featured;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _showFullQr(context),
      child: Container(
        decoration: BoxDecoration(
          color: featured ? AppColors.deep : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border:
              featured ? null : Border.all(color: AppColors.borderColor),
          boxShadow: featured
              ? [
                  BoxShadow(
                      color: AppColors.deep.withAlpha(46),
                      blurRadius: 36,
                      offset: const Offset(0, 16))
                ]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            if (featured)
              Container(
                height: 4,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [AppColors.coral, AppColors.gold]),
                ),
              ),

            // main content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // QR preview
                  Container(
                    width: 64,
                    height: 64,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: QrImageView(
                      data: registration.registrationCode,
                      version: QrVersions.auto,
                      eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: AppColors.deep),
                      dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: AppColors.deep),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Eyebrow(
                          registration.status.toUpperCase(),
                          color: featured ? AppColors.gold : AppColors.coral,
                          dot: true,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Registration #${registration.registrationCode}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'monospace',
                            color: featured
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Qty: ${registration.quantity}',
                          style: TextStyle(
                            fontSize: 11,
                            color: featured
                                ? Colors.white60
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.qr_code_2,
                      size: 22,
                      color: featured ? Colors.white : AppColors.deep),
                ],
              ),
            ),

            // dashed divider with cutouts
            Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Divider(
                    color:
                        featured ? Colors.white24 : AppColors.borderColor,
                    height: 1,
                  ),
                ),
                Positioned(
                  left: -8,
                  top: -8,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: -8,
                  top: -8,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),

            // footer
            Container(
              color: featured
                  ? Colors.white.withAlpha(10)
                  : AppColors.low,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          registration.registrationCode,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.5,
                            color: featured
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tap to present',
                          style: TextStyle(
                            fontSize: 10,
                            color: featured
                                ? Colors.white54
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // cancel button
                  if (registration.isCancellable)
                    GestureDetector(
                      onTap: () => _confirmCancel(context, ref),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.red.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.red,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  Icon(Icons.chevron_right,
                      size: 18,
                      color: featured
                          ? Colors.white38
                          : AppColors.textMuted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFullQr(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            _QrFullScreen(registration: registration),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel registration?',
            style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700)),
        content: const Text(
            'This will cancel your registration. This cannot be undone.',
            style: TextStyle(fontFamily: 'Manrope')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep it')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Cancel registration',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      try {
        await ref.read(registrationRepositoryProvider).cancel(registration.id);
        ref.invalidate(myRegistrationsProvider);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to cancel: $e')),
          );
        }
      }
    }
  }
}

/// Full-screen dark QR ticket using real registration_code.
class _QrFullScreen extends StatelessWidget {
  const _QrFullScreen({required this.registration});
  final Registration registration;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deep,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(20),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(Icons.arrow_back,
                          size: 20, color: Colors.white),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(20),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.brightness_high,
                            size: 12, color: Colors.white70),
                        SizedBox(width: 5),
                        Text(
                          'MAX BRIGHTNESS',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.ios_share,
                      size: 22, color: Colors.white60),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(127),
                            blurRadius: 60,
                            offset: const Offset(0, 24),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            height: 5,
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                  colors: [AppColors.coral, AppColors.gold]),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          Eyebrow('Event registration',
                              color: AppColors.textMuted, dot: false),
                          const SizedBox(height: 8),
                          Text(
                            registration.registrationCode,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 3,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            width: 210,
                            height: 210,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                  color: AppColors.deep, width: 2.5),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: QrImageView(
                              data: registration.registrationCode,
                              version: QrVersions.auto,
                              eyeStyle: const QrEyeStyle(
                                  eyeShape: QrEyeShape.square,
                                  color: AppColors.deep),
                              dataModuleStyle: const QrDataModuleStyle(
                                  dataModuleShape:
                                      QrDataModuleShape.square,
                                  color: AppColors.deep),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Status: ${registration.status.toUpperCase()}',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Show at the door · works offline',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.low,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.wifi_off,
                                    size: 13, color: AppColors.textMuted),
                                SizedBox(width: 5),
                                Text(
                                  'Cached at registration — no signal needed.',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'Done',
                      onPressed: () => Navigator.pop(context),
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DarkAction extends StatelessWidget {
  const _DarkAction(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
