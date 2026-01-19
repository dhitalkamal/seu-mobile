import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:sansaar_mobile/features/events/domain/models/event.dart';
import 'package:sansaar_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:sansaar_mobile/features/saved/presentation/providers/saved_events_provider.dart';
import 'package:sansaar_mobile/features/events/presentation/providers/events_provider.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/app_error_widget.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/loading_widget.dart';

const _imgs = [
  'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800&q=80',
  'https://images.unsplash.com/photo-1519671482749-fd09be7ccebf?w=800&q=80',
  'https://images.unsplash.com/photo-1556761175-5973dc0f32e7?w=800&q=80',
  'https://images.unsplash.com/photo-1505373877841-8d25f7d46678?w=800&q=80',
  'https://images.unsplash.com/photo-1475721027785-f74eccf877e2?w=800&q=80',
  'https://images.unsplash.com/photo-1591115765373-5207764f72e7?w=800&q=80',
];

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(publicEventsProvider((search: null, isFree: null)));
    final user = ref.watch(authProvider).valueOrNull;
    final now = DateTime.now();
    final dateStr = DateFormat('EEE MMM d').format(now).toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: eventsAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => AppErrorWidget(
          message: e.toString().replaceFirst('Exception: ', ''),
          onRetry: () => ref.invalidate(publicEventsProvider),
        ),
        data: (events) => RefreshIndicator(
          color: AppColors.navy,
          onRefresh: () async => ref.invalidate(publicEventsProvider),
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 4, 22, 18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MonoLabel(dateStr, size: 10, color: AppColors.textMuted, tracking: 1.0),
                              const SizedBox(height: 4),
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.6, height: 1.1),
                                  children: [
                                    TextSpan(text: user != null ? 'Hello, ${user.firstName} ' : 'Hello '),
                                    const TextSpan(text: '-', style: TextStyle(fontStyle: FontStyle.italic, color: AppColors.coral, fontFamily: 'serif')),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push(Routes.notifications),
                          child: Stack(
                            children: [
                              Container(
                                width: 38, height: 38,
                                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(11), border: Border.all(color: AppColors.borderColor)),
                                child: const Icon(Icons.notifications_outlined, size: 20, color: AppColors.textPrimary),
                              ),
                              Consumer(
                                builder: (ctx, cref, _) {
                                  final count = cref.watch(unreadCountProvider).valueOrNull ?? 0;
                                  if (count == 0) return const SizedBox.shrink();
                                  return Positioned(
                                    top: -2, right: -2,
                                    child: Container(
                                      width: 14, height: 14,
                                      decoration: const BoxDecoration(color: AppColors.coral, shape: BoxShape.circle),
                                      child: Center(child: Text('$count', style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.white))),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Editorial hero
              if (events.isNotEmpty)
                SliverToBoxAdapter(child: _HeroCard(event: events[0], imageUrl: _imgs[0])),

              // Curated for you
              if (events.length > 1) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 28, 22, 12),
                    child: _SectionHeader(label: 'CURATED FOR YOU', action: 'See all'),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 240,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(22, 0, 22, 0),
                      itemCount: events.length - 1,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => _HorizontalCard(event: events[i + 1], imageUrl: _imgs[(i + 1) % _imgs.length]),
                    ),
                  ),
                ),
              ],

              // Browse by format
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 28, 22, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('BROWSE BY FORMAT', color: AppColors.gold),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _CategoryTile(label: 'Summits', icon: Icons.event_outlined, color: AppColors.lavender),
                          const SizedBox(width: 8),
                          _CategoryTile(label: 'Galas', icon: Icons.celebration_outlined, color: AppColors.softCoral),
                          const SizedBox(width: 8),
                          _CategoryTile(label: 'Workshops', icon: Icons.build_outlined, color: AppColors.peach),
                          const SizedBox(width: 8),
                          _CategoryTile(label: 'Lectures', icon: Icons.menu_book_outlined, color: AppColors.mint),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // From institutions you follow
              if (events.length > 3) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 12),
                    child: _SectionHeader(label: 'FROM INSTITUTIONS YOU FOLLOW', action: 'Manage', labelColor: AppColors.coral),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _FollowingCard(event: events[i + 3], imageUrl: _imgs[(i + 3) % _imgs.length]),
                      ),
                      childCount: (events.length - 3).clamp(0, 3),
                    ),
                  ),
                ),
              ] else
                const SliverToBoxAdapter(child: SizedBox(height: 100)),

              // empty state
              if (events.isEmpty)
                SliverFillRemaining(
                  child: _EmptyState(onRefresh: () => ref.invalidate(publicEventsProvider)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// 380px editorial hero

class _HeroCard extends ConsumerWidget {
  const _HeroCard({required this.event, required this.imageUrl});
  final Event event;
  final String imageUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedIds = ref.watch(savedEventsProvider).valueOrNull ?? {};
    final isSaved = savedIds.contains(event.id);
    return GestureDetector(
      onTap: () => context.push(Routes.eventDetail(event.id)),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 22),
        height: 380,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: AppColors.low),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: AppColors.low),
              errorWidget: (_, __, ___) => Container(color: AppColors.deep)),
            // gradient
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  stops: [0.0, 1.0],
                  colors: [Color(0x26000518), Color(0xD9000518)],
                ),
              ),
            ),
            // top chips
            Positioned(
              top: 18, left: 18, right: 18,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(46),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(children: [
                      Icon(Icons.circle, size: 6, color: AppColors.gold),
                      SizedBox(width: 5),
                      Text('FEATURED - THIS WEEK', style: TextStyle(fontFamily: 'monospace', fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: Colors.white)),
                    ]),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => ref.read(savedEventsProvider.notifier).toggle(event.id),
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(color: Colors.black.withAlpha(90), shape: BoxShape.circle),
                      child: Icon(
                        isSaved ? Icons.bookmark_rounded : Icons.bookmark_border,
                        size: 18, color: isSaved ? AppColors.gold : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // bottom content
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MonoLabel(
                      '${event.location.toUpperCase()} - ${event.status.toUpperCase()}',
                      size: 10, color: Colors.white70, tracking: 0.8,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.8, height: 1.05),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      event.description.length > 80 ? '${event.description.substring(0, 80)}...' : event.description,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 13.5, color: Colors.white70, height: 1.5),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.push('/checkout/cart?eventId=${event.id}&title=${Uri.encodeComponent(event.title)}'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                            child: Row(children: [
                              Text(
                                event.isFree ? 'Register - Free' : 'Register - ${event.priceDisplay}',
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.deep),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_forward, size: 14, color: AppColors.deep),
                            ]),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(30),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(children: [
                            // avatar stack
                            SizedBox(
                              width: 42,
                              child: Stack(
                                children: List.generate(3, (i) => Positioned(
                                  left: i * 12.0,
                                  child: Container(
                                    width: 18, height: 18,
                                    decoration: BoxDecoration(
                                      color: [AppColors.coral, AppColors.gold, AppColors.lavender][i],
                                      shape: BoxShape.circle,
                                      border: const Border.fromBorderSide(BorderSide(color: Colors.white, width: 1.5)),
                                    ),
                                  ),
                                )),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${event.registeredCount} going',
                              style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w500),
                            ),
                          ]),
                        ),
                      ],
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

// 230px horizontal scroll card

class _HorizontalCard extends StatelessWidget {
  const _HorizontalCard({required this.event, required this.imageUrl});
  final Event event;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d').format(event.startDate).toUpperCase();
    return GestureDetector(
      onTap: () => context.push(Routes.eventDetail(event.id)),
      child: Container(
        width: 230,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: imageUrl, width: 230, height: 140, fit: BoxFit.cover,
                  placeholder: (_, __) => Container(height: 140, color: AppColors.low),
                  errorWidget: (_, __, ___) => Container(height: 140, color: AppColors.low),
                ),
                Positioned(
                  top: 10, left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: Colors.white.withAlpha(240), borderRadius: BorderRadius.circular(6)),
                    child: Text(dateStr, style: const TextStyle(fontFamily: 'monospace', fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: AppColors.deep)),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(event.status.toUpperCase(), color: AppColors.coral, dot: true),
                  const SizedBox(height: 4),
                  Text(event.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: AppColors.textPrimary, height: 1.25)),
                  const SizedBox(height: 4),
                  Text(
                    '${event.location} - ${event.priceDisplay}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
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

// 

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.label, required this.icon, required this.color});
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Icon(icon, size: 22, color: AppColors.deep),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.deep)),
          ],
        ),
      ),
    );
  }
}

// 

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, this.action, this.labelColor = AppColors.textMuted});
  final String label;
  final String? action;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Eyebrow(label, color: labelColor, dot: false),
        if (action != null)
          Text(action!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
      ],
    );
  }
}

// 

class _FollowingCard extends StatelessWidget {
  const _FollowingCard({required this.event, required this.imageUrl});
  final Event event;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d').format(event.startDate).toUpperCase();
    return GestureDetector(
      onTap: () => context.push(Routes.eventDetail(event.id)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderColor)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(imageUrl: imageUrl, width: 68, height: 68, fit: BoxFit.cover,
                placeholder: (_, __) => Container(width: 68, height: 68, color: AppColors.low),
                errorWidget: (_, __, ___) => Container(width: 68, height: 68, color: AppColors.low)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MonoLabel(dateStr, size: 9.5, color: AppColors.coral, tracking: 0.6),
                  const SizedBox(height: 3),
                  Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: -0.2, color: AppColors.textPrimary)),
                  const SizedBox(height: 3),
                  Text(event.location, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

// 

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onRefresh});
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.event_outlined, size: 36, color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            const Display('No events yet', size: 22),
            const SizedBox(height: 10),
            const SerifItalic('Events published by organisers will appear here.', size: 14, color: AppColors.textMuted),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: onRefresh,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(color: AppColors.deep, borderRadius: BorderRadius.circular(12)),
                child: const Text('Refresh', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
