import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/features/registration/presentation/providers/registration_provider.dart';
import 'package:mobile/features/tickets/domain/models/ticket.dart';
import 'package:mobile/features/tickets/presentation/providers/tickets_provider.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/app_error_widget.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:mobile/shared/widgets/loading_widget.dart';

class TicketsScreen extends ConsumerStatefulWidget {
  const TicketsScreen({super.key});

  @override
  ConsumerState<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends ConsumerState<TicketsScreen> {
  Timer? _retryTimer;

  @override
  void initState() {
    super.initState();
    // poll every 30 seconds while offline so we reconnect automatically
    _retryTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (ref.read(isOfflineModeProvider)) {
        ref.invalidate(myRegistrationsProvider);
      }
    });
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOffline = ref.watch(isOfflineModeProvider);
    final ticketsAsync = ref.watch(ticketsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ticketsAsync.when(
          loading: () => const LoadingWidget(),
          error: (e, _) => AppErrorWidget(
            error: e,
            onRetry: () => ref.invalidate(ticketsProvider),
          ),
          data: (tickets) {
            final upcoming = tickets
                .where((t) => t.status == 'confirmed' || t.status == 'pending')
                .toList();
            final past = tickets.where((t) => t.status == 'cancelled').toList();
            final waitlisted = tickets.where((t) => t.status == 'waitlisted').toList();

            return CustomScrollView(
              slivers: [
                // offline mode banner
                if (isOffline)
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF92400E),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.wifi_off, size: 16, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Offline mode - showing cached tickets',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        const Expanded(child: Display('My tickets', size: 28)),
                        MonoLabel('${upcoming.length} UPCOMING', color: AppColors.textMuted, size: 11),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(22, 4, 22, 0),
                    child: Text('Tap any ticket to show the QR full screen.',
                        style: TextStyle(fontSize: 13.5, color: AppColors.textMuted, fontStyle: FontStyle.italic)),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          _TabChip(label: 'Upcoming - ${upcoming.length}', active: true),
                          _TabChip(label: 'Past - ${past.length}'),
                          _TabChip(label: 'Waitlist - ${waitlisted.length}'),
                        ],
                      ),
                    ),
                  ),
                ),
                if (upcoming.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: Text('No tickets yet.\nRegister for an event to see it here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.6)),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _TicketCard(ticket: upcoming[i], featured: i == 0),
                        ),
                        childCount: upcoming.length,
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
          boxShadow: active ? [BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 3, offset: const Offset(0, 1))] : null,
        ),
        child: Text(label, textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                color: active ? AppColors.textPrimary : AppColors.textMuted)),
      ),
    );
  }
}

class _TicketCard extends ConsumerWidget {
  const _TicketCard({required this.ticket, this.featured = false});
  final Ticket ticket;
  final bool featured;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _showFullQr(context, ref),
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
            if (featured)
              Container(
                height: 4,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [AppColors.coral, AppColors.gold]),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 64, height: 64,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10)),
                    child: QrImageView(
                      data: ticket.id,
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
                            Eyebrow('● ${ticket.eventDate}', color: featured ? AppColors.gold : AppColors.coral, dot: false),
                            if (featured) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(color: Colors.white.withAlpha(28), borderRadius: BorderRadius.circular(20)),
                                child: Text(ticket.countdown, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: AppColors.gold)),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(ticket.eventTitle, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, letterSpacing: -0.3,
                                color: featured ? Colors.white : AppColors.textPrimary, height: 1.2)),
                        const SizedBox(height: 3),
                        Text(ticket.eventLocation,
                            style: TextStyle(fontSize: 11, color: featured ? Colors.white60 : AppColors.textMuted)),
                      ],
                    ),
                  ),
                  Icon(Icons.qr_code_2, size: 22, color: featured ? Colors.white : AppColors.deep),
                ],
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Divider(color: featured ? Colors.white24 : AppColors.borderColor, height: 1),
                ),
                Positioned(left: -8, top: -8, child: Container(width: 16, height: 16,
                    decoration: BoxDecoration(color: AppColors.background, shape: BoxShape.circle))),
                Positioned(right: -8, top: -8, child: Container(width: 16, height: 16,
                    decoration: BoxDecoration(color: AppColors.background, shape: BoxShape.circle))),
              ],
            ),
            Container(
              color: featured ? Colors.white.withAlpha(10) : AppColors.low,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ticket.code, style: TextStyle(fontFamily: 'monospace', fontSize: 13,
                            fontWeight: FontWeight.w700, letterSpacing: 2.5,
                            color: featured ? Colors.white : AppColors.textPrimary)),
                        const SizedBox(height: 2),
                        Text('Tap to present', style: TextStyle(fontSize: 10, color: featured ? Colors.white54 : AppColors.textMuted)),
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

  void _showFullQr(BuildContext context, WidgetRef ref) {
    final user = ref.read(authProvider).valueOrNull;
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (_, __, ___) => _QrFullScreen(
        ticket: ticket,
        userName: user?.fullName ?? 'Attendee',
      ),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    ));
  }
}

class _QrFullScreen extends StatelessWidget {
  const _QrFullScreen({required this.ticket, required this.userName});
  final Ticket ticket;
  final String userName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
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
                      width: 38, height: 38,
                      decoration: BoxDecoration(color: Colors.white.withAlpha(20), borderRadius: BorderRadius.circular(11)),
                      child: const Icon(Icons.arrow_back, size: 20, color: Colors.white),
                    ),
                  ),
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white.withAlpha(20), borderRadius: BorderRadius.circular(999)),
                        child: const Row(children: [
                          Icon(Icons.circle, size: 7, color: Colors.greenAccent),
                          SizedBox(width: 5),
                          Text('BRIGHTNESS MAX', style: TextStyle(fontFamily: 'monospace', fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: Colors.white)),
                        ]),
                      ),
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
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: Colors.black.withAlpha(100), blurRadius: 60, offset: const Offset(0, 24))],
                      ),
                      child: Column(
                        children: [
                          Container(
                            height: 5,
                            margin: const EdgeInsets.only(bottom: 18),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(colors: [AppColors.coral, AppColors.gold]),
                              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                            ),
                          ),
                          MonoLabel('● ${ticket.eventLocation.toUpperCase()}', size: 9.5, color: AppColors.textMuted, tracking: 1.0),
                          const SizedBox(height: 8),
                          Text(ticket.eventTitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: AppColors.textPrimary)),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.event_outlined, size: 13, color: AppColors.textMuted),
                              const SizedBox(width: 4),
                              Text(ticket.eventDateTime, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                              const SizedBox(width: 14),
                              const Icon(Icons.place_outlined, size: 13, color: AppColors.textMuted),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(ticket.eventLocation, overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Container(
                            width: 210, height: 210,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: AppColors.deep, width: 2.5),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: QrImageView(
                              data: ticket.code,
                              version: QrVersions.auto,
                              eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.deep),
                              dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.deep),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(ticket.code.replaceAll('-', ' - '),
                              style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700, letterSpacing: 3.5, fontSize: 18, color: AppColors.textPrimary)),
                          const SizedBox(height: 5),
                          Text('${ticket.registration.quantity} attendee - General admission',
                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(10)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.badge_outlined, size: 14, color: AppColors.textMuted),
                                const SizedBox(width: 5),
                                Text(userName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(children: [
                        Icon(Icons.wifi_off, size: 22, color: AppColors.gold),
                        SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Works offline', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white)),
                          SizedBox(height: 3),
                          Text('Cached at registration, no signal needed at the door.', style: TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4)),
                        ])),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _DarkActionBtn(icon: Icons.calendar_month_outlined, label: 'Calendar'),
                        const SizedBox(width: 8),
                        _DarkActionBtn(icon: Icons.place_outlined, label: 'Map'),
                        const SizedBox(width: 8),
                        _DarkActionBtn(icon: Icons.ios_share, label: 'Share'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: double.infinity, height: 56,
                        decoration: BoxDecoration(color: AppColors.deep, borderRadius: BorderRadius.circular(14)),
                        child: const Center(
                          child: Text('Done', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ),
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

class _DarkActionBtn extends StatelessWidget {
  const _DarkActionBtn({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: Colors.white.withAlpha(16), borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(height: 5),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
