import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/features/events/domain/models/event.dart';
import 'package:sansaar_mobile/features/events/presentation/providers/events_provider.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/app_error_widget.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/loading_widget.dart';
import 'package:sansaar_mobile/shared/widgets/primary_button.dart';

class TicketsScreen extends ConsumerWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(myEventsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: eventsAsync.when(
          loading: () => const LoadingWidget(),
          error: (e, _) => AppErrorWidget(
            message: e.toString().replaceFirst('Exception: ', ''),
            onRetry: () => ref.invalidate(myEventsProvider),
          ),
          data: (events) => CustomScrollView(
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
                        '${events.length} UPCOMING',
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
                  child: SerifItalic('Tap any ticket to show the QR full screen.', size: 14),
                ),
              ),

              // tab switcher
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
                        _TabChip(label: 'Upcoming · ${events.length}', active: true),
                        _TabChip(label: 'Past'),
                        _TabChip(label: 'Waitlist'),
                      ],
                    ),
                  ),
                ),
              ),

              if (events.isEmpty)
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
                        child: _TicketCard(event: events[i], featured: i == 0),
                      ),
                      childCount: events.length,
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
          boxShadow: active ? [BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 3, offset: const Offset(0, 1))] : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w600,
            color: active ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

/// Beautiful ticket card — navy for first/featured, white for rest.
class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.event, this.featured = false});

  final Event event;
  final bool featured;

  // Fake ticket code derived from event id
  String get _code {
    final h = event.id.hashCode.abs().toRadixString(16).toUpperCase();
    final part = h.padLeft(8, '0');
    return '${part.substring(0, 4)}-${part.substring(4, 8)}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showFullQr(context),
      child: Container(
        decoration: BoxDecoration(
          color: featured ? AppColors.deep : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: featured ? null : Border.all(color: AppColors.borderColor),
          boxShadow: featured ? [BoxShadow(color: AppColors.deep.withAlpha(46), blurRadius: 36, offset: const Offset(0, 16))] : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // top accent stripe on featured
            if (featured)
              Container(
                height: 4,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.coral, AppColors.gold],
                  ),
                ),
              ),

            // main content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // small QR preview
                  Container(
                    width: 64,
                    height: 64,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: QrImageView(
                      data: event.id,
                      version: QrVersions.auto,
                      eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.deep),
                      dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.deep),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Eyebrow(
                              DateFormat('MMM d').format(event.startDate).toUpperCase(),
                              color: featured ? AppColors.gold : AppColors.coral,
                              dot: true,
                            ),
                            if (featured) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(28),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'NEXT UP',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: featured ? Colors.white : AppColors.textPrimary,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          event.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: featured ? Colors.white60 : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.qr_code_2, size: 22, color: featured ? Colors.white : AppColors.deep),
                ],
              ),
            ),

            // dashed divider with side cutouts
            Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Divider(
                    color: featured ? Colors.white24 : AppColors.borderColor,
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

            // barcode footer
            Container(
              color: featured ? Colors.white.withAlpha(10) : AppColors.low,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _code,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.5,
                            color: featured ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tap to present',
                          style: TextStyle(
                            fontSize: 10,
                            color: featured ? Colors.white54 : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 18, color: featured ? Colors.white38 : AppColors.textMuted),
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
        pageBuilder: (_, __, ___) => _QrFullScreen(event: event, code: _code),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }
}

// ── Full-screen dark QR ticket presentation
class _QrFullScreen extends StatelessWidget {
  const _QrFullScreen({required this.event, required this.code});

  final Event event;
  final String code;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deep,
      body: SafeArea(
        child: Column(
          children: [
            // top bar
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
                      child: const Icon(Icons.arrow_back, size: 20, color: Colors.white),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(20),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.brightness_high, size: 12, color: Colors.white70),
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
                  const Icon(Icons.ios_share, size: 22, color: Colors.white60),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    // white ticket card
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
                          // top stripe
                          Container(
                            height: 5,
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [AppColors.coral, AppColors.gold]),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          Eyebrow(event.location.toUpperCase(), color: AppColors.textMuted, dot: false),
                          const SizedBox(height: 8),
                          Text(
                            event.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                              color: AppColors.textPrimary,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.event_outlined, size: 13, color: AppColors.textMuted),
                              const SizedBox(width: 4),
                              Text(
                                DateFormat('EEE, MMM d · h:mm a').format(event.startDate),
                                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // QR code
                          Container(
                            width: 210,
                            height: 210,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: AppColors.deep, width: 2.5),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: QrImageView(
                              data: event.id,
                              version: QrVersions.auto,
                              eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.deep),
                              dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.deep),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            code,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w700,
                              letterSpacing: 3,
                              fontSize: 18,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Show at the door · works offline',
                            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.low,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.wifi_off, size: 13, color: AppColors.textMuted),
                                SizedBox(width: 5),
                                Text(
                                  'Cached at registration — no signal needed.',
                                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // action buttons
                    Row(
                      children: [
                        Expanded(
                          child: _DarkAction(icon: Icons.calendar_month_outlined, label: 'Calendar', onTap: () {}),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _DarkAction(icon: Icons.directions_outlined, label: 'Directions', onTap: () {}),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _DarkAction(
                            icon: Icons.open_in_new,
                            label: 'Details',
                            onTap: () {
                              Navigator.pop(context);
                              context.push(Routes.eventDetail(event.id));
                            },
                          ),
                        ),
                      ],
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
  const _DarkAction({required this.icon, required this.label, required this.onTap});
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
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
