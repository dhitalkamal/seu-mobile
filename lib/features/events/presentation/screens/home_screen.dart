import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:sansaar_mobile/features/events/domain/models/event.dart';
import 'package:sansaar_mobile/features/events/presentation/providers/events_provider.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/app_error_widget.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/loading_widget.dart';

// Curated hero images per event index (Unsplash)
const _heroImages = [
  'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800&q=80',
  'https://images.unsplash.com/photo-1519671482749-fd09be7ccebf?w=800&q=80',
  'https://images.unsplash.com/photo-1556761175-5973dc0f32e7?w=800&q=80',
  'https://images.unsplash.com/photo-1505373877841-8d25f7d46678?w=800&q=80',
  'https://images.unsplash.com/photo-1591115765373-5207764f72e7?w=800&q=80',
  'https://images.unsplash.com/photo-1475721027785-f74eccf877e2?w=800&q=80',
];

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(publicEventsProvider((search: null, isFree: null)));
    final user = ref.watch(authProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // editorial header
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Eyebrow('DISCOVER', color: AppColors.coral),
                          const SizedBox(height: 6),
                          Display(
                            user != null ? 'Hi ${user.firstName}' : 'Events for you',
                            size: 30,
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.push(Routes.notifications),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderColor),
                            ),
                            child: const Icon(Icons.notifications_outlined, size: 20, color: AppColors.navy),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => context.push(Routes.scanner),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderColor),
                            ),
                            child: const Icon(Icons.qr_code_scanner, size: 20, color: AppColors.navy),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // category chips
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 0, 18),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _CategoryChip(label: 'All', active: true),
                    _CategoryChip(label: 'Free'),
                    _CategoryChip(label: 'This week'),
                    _CategoryChip(label: 'Online'),
                    _CategoryChip(label: 'Music'),
                    _CategoryChip(label: 'Tech'),
                    const SizedBox(width: 6),
                  ],
                ),
              ),
            ),
          ),

          eventsAsync.when(
            loading: () => const SliverFillRemaining(child: LoadingWidget()),
            error: (e, _) => SliverFillRemaining(
              child: AppErrorWidget(
                message: e.toString().replaceFirst('Exception: ', ''),
                onRetry: () => ref.invalidate(publicEventsProvider),
              ),
            ),
            data: (events) {
              if (events.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.low,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.event_outlined,
                              size: 36,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Display('No events yet', size: 22),
                          const SizedBox(height: 10),
                          const SerifItalic(
                            'Events published by organisers will appear here. Check back soon.',
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 28),
                          GestureDetector(
                            onTap: () => ref.invalidate(publicEventsProvider),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              decoration: BoxDecoration(
                                color: AppColors.deep,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Refresh',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    if (i == 0) {
                      return _HeroEventCard(event: events[0], imageUrl: _heroImages[0]);
                    }
                    if (i == 1 && events.length > 1) {
                      return _SectionHeader(label: 'UPCOMING', action: 'See all');
                    }
                    final eventIdx = i - 1;
                    if (eventIdx >= events.length) return null;
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: _CompactEventCard(
                        event: events[eventIdx],
                        imageUrl: _heroImages[eventIdx % _heroImages.length],
                      ),
                    );
                  },
                  childCount: events.length + 1,
                ),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }
}

// ── Full-bleed hero card (first event)
class _HeroEventCard extends StatelessWidget {
  const _HeroEventCard({required this.event, required this.imageUrl});

  final Event event;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(Routes.eventDetail(event.id)),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        height: 280,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.low,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: AppColors.low),
              errorWidget: (_, __, ___) => Container(color: AppColors.low),
            ),
            // gradient overlay
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.3, 1.0],
                  colors: [Colors.transparent, Color(0xCC000000)],
                ),
              ),
            ),
            // content
            Positioned(
              left: 18,
              right: 18,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SeuPill(
                        '● ${DateFormat('MMM d').format(event.startDate).toUpperCase()}',
                        bg: AppColors.coral,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      SeuPill(
                        event.priceDisplay.toUpperCase(),
                        bg: Colors.white.withAlpha(28),
                        color: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 12, color: Colors.white60),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white60,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // bookmark button
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(24),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.bookmark_outline, size: 18, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section header
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, this.action});

  final String label;
  final String? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Eyebrow(label, color: AppColors.coral),
          if (action != null)
            Text(
              action!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}

// ── Compact horizontal event card
class _CompactEventCard extends StatelessWidget {
  const _CompactEventCard({required this.event, required this.imageUrl});

  final Event event;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(Routes.eventDetail(event.id)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderColor),
        ),
        child: Row(
          children: [
            // photo
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(width: 72, height: 72, color: AppColors.low),
                errorWidget: (_, __, ___) => Container(width: 72, height: 72, color: AppColors.low),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(
                    '${DateFormat('MMM d').format(event.startDate).toUpperCase()} · ${event.status.toUpperCase()}',
                    color: AppColors.coral,
                    dot: false,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: AppColors.textPrimary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 11, color: AppColors.textMuted),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          event.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _PriceBadge(event: event),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceBadge extends StatelessWidget {
  const _PriceBadge({required this.event});
  final Event event;

  @override
  Widget build(BuildContext context) {
    final free = event.isFree;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: free ? AppColors.mint : AppColors.peach,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        event.priceDisplay,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: free ? const Color(0xFF166534) : const Color(0xFF92400E),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, this.active = false});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: active ? AppColors.deep : AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: active ? AppColors.deep : AppColors.borderColor,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: active ? Colors.white : AppColors.textSecondary,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}
