import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/features/events/domain/models/event.dart';
import 'package:mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:mobile/features/saved/presentation/providers/saved_events_provider.dart';
import 'package:mobile/features/events/presentation/providers/events_provider.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/app_error_widget.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:mobile/shared/widgets/event_image.dart';
import 'package:mobile/shared/widgets/loading_widget.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(publicEventsProvider((search: null, isFree: null, isOnline: null, organizerId: null)));
    final user = ref.watch(authProvider).valueOrNull;
    final now = DateTime.now();
    final dateStr = DateFormat('EEE, MMM d').format(now).toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: eventsAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => AppErrorWidget(
          error: e,
          onRetry: () => ref.invalidate(publicEventsProvider),
        ),
        data: (events) {
          // split into upcoming (future) and past
          final upcoming = events.where((e) => e.startDate.isAfter(now)).toList()
            ..sort((a, b) => a.startDate.compareTo(b.startDate));
          final featured = upcoming.isNotEmpty ? upcoming.first : (events.isNotEmpty ? events.first : null);
          final rest = events.where((e) => e.id != featured?.id).toList();

          return RefreshIndicator(
            color: AppColors.navy,
            onRefresh: () async => ref.invalidate(publicEventsProvider),
            child: CustomScrollView(
              slivers: [
                // header
                SliverToBoxAdapter(
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                MonoLabel(dateStr, size: 9.5, color: AppColors.textMuted, tracking: 1.2),
                                const SizedBox(height: 2),
                                Text(
                                  user != null ? 'Hello, ${user.firstName}' : 'Hello',
                                  style: GoogleFonts.spaceGrotesk(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: AppColors.textPrimary),
                                ),
                              ],
                            ),
                          ),
                          // search shortcut
                          GestureDetector(
                            onTap: () => context.push('/search'),
                            child: Container(
                              width: 38, height: 38,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(11), border: Border.all(color: AppColors.borderColor)),
                              child: const Icon(Icons.search, size: 19, color: AppColors.textSecondary),
                            ),
                          ),
                          // notification bell
                          GestureDetector(
                            onTap: () => context.push(Routes.notifications),
                            child: Stack(
                              children: [
                                Container(
                                  width: 38, height: 38,
                                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(11), border: Border.all(color: AppColors.borderColor)),
                                  child: const Icon(Icons.notifications_outlined, size: 19, color: AppColors.textSecondary),
                                ),
                                Consumer(
                                  builder: (ctx, cref, _) {
                                    final count = cref.watch(unreadCountProvider).valueOrNull ?? 0;
                                    if (count == 0) return const SizedBox.shrink();
                                    return Positioned(
                                      top: -2, right: -2,
                                      child: Container(
                                        width: 16, height: 16,
                                        decoration: const BoxDecoration(color: AppColors.coral, shape: BoxShape.circle),
                                        child: Center(child: Text('$count', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white))),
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

                // happening soon countdown strip
                if (upcoming.isNotEmpty)
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 56,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(22, 10, 22, 10),
                        itemCount: upcoming.length.clamp(0, 6),
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, i) => _CountdownChip(event: upcoming[i]),
                      ),
                    ),
                  ),

                // featured hero
                if (featured != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
                      child: _HeroCard(event: featured),
                    ),
                  ),

                // browse by format
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Eyebrow('BROWSE BY FORMAT', color: AppColors.gold),
                        const SizedBox(height: 10),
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

                // all events list
                if (rest.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 24, 22, 10),
                      child: _SectionHeader(label: 'ALL EVENTS', action: 'See all'),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _EventListTile(event: rest[i]),
                        ),
                        childCount: rest.length,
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
          );
        },
      ),
    );
  }
}

// countdown chip for the horizontal strip

class _CountdownChip extends StatelessWidget {
  const _CountdownChip({required this.event});
  final Event event;

  @override
  Widget build(BuildContext context) {
    final diff = event.startDate.difference(DateTime.now());
    final label = diff.inDays > 0 ? '${diff.inDays}d' : diff.inHours > 0 ? '${diff.inHours}h' : 'NOW';
    final isToday = diff.inDays == 0 && diff.inHours >= 0;

    return GestureDetector(
      onTap: () => context.push(Routes.eventDetail(event.id)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isToday ? AppColors.coral : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isToday ? AppColors.coral : AppColors.borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22, height: 22,
              decoration: BoxDecoration(
                color: isToday ? Colors.white.withValues(alpha: 0.2) : AppColors.low,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Text(label, style: GoogleFonts.jetBrainsMono(fontSize: 8, fontWeight: FontWeight.w800, color: isToday ? Colors.white : AppColors.navy)),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: Text(
                event.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: isToday ? Colors.white : AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// compact hero card - 280px

class _HeroCard extends ConsumerWidget {
  const _HeroCard({required this.event});
  final Event event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedIds = ref.watch(savedEventsProvider).valueOrNull ?? {};
    final isSaved = savedIds.contains(event.id);
    final daysUntil = event.startDate.difference(DateTime.now()).inDays;

    return GestureDetector(
      onTap: () => context.push(Routes.eventDetail(event.id)),
      child: Container(
        height: 280,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: AppColors.low),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            EventImage(eventId: event.id, imageUrl: event.coverImage, eventTitle: event.title, fit: BoxFit.cover),
            // gradient overlay
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  stops: [0.3, 1.0],
                  colors: [Color(0x10000518), Color(0xE0000518)],
                ),
              ),
            ),
            // top row: countdown + bookmark
            Positioned(
              top: 14, left: 14, right: 14,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, size: 5, color: daysUntil <= 1 ? AppColors.coral : AppColors.gold),
                        const SizedBox(width: 5),
                        Text(
                          daysUntil > 0 ? 'IN $daysUntil DAYS' : daysUntil == 0 ? 'TODAY' : 'FEATURED',
                          style: GoogleFonts.jetBrainsMono(fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => ref.read(savedEventsProvider.notifier).toggle(event.id),
                    child: Container(
                      width: 34, height: 34,
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
                      child: Icon(
                        isSaved ? Icons.bookmark_rounded : Icons.bookmark_border,
                        size: 16, color: isSaved ? AppColors.gold : Colors.white,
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
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // location + date
                    Text(
                      '${event.location} · ${event.dateTimeDisplay}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.jetBrainsMono(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: Colors.white60),
                    ),
                    const SizedBox(height: 6),
                    // title
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.spaceGrotesk(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.6, height: 1.1, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    // action row
                    Row(
                      children: [
                        // register button
                        GestureDetector(
                          onTap: () => context.push('/checkout/cart?eventId=${event.id}&title=${Uri.encodeComponent(event.title)}'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                            child: Text(
                              event.isFree ? 'Register · Free' : 'Register · ${event.priceDisplay}',
                              style: GoogleFonts.spaceGrotesk(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.deep),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // attendee count
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.people_outline, size: 14, color: Colors.white70),
                              const SizedBox(width: 5),
                              Text(
                                '${event.registeredCount}',
                                style: GoogleFonts.jetBrainsMono(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        // spots left badge
                        if (!event.isAtCapacity)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: event.spotsLeft < 10 ? AppColors.coral.withValues(alpha: 0.2) : AppColors.success.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${event.spotsLeft} left',
                              style: GoogleFonts.jetBrainsMono(fontSize: 9, fontWeight: FontWeight.w700, color: event.spotsLeft < 10 ? AppColors.coral : AppColors.success),
                            ),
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

// category tile

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.label, required this.icon, required this.color});
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () => context.push("/search?category=${label.toLowerCase()}"),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
          child: Column(
            children: [
              Icon(icon, size: 20, color: AppColors.deep),
              const SizedBox(height: 5),
              Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.deep)),
            ],
          ),
        ),
      ),
    );
  }
}

// section header

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, this.action});
  final String label;
  final String? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Eyebrow(label, color: AppColors.textMuted, dot: false),
        if (action != null)
          GestureDetector(
            onTap: () {
              if (action == "See all") context.push("/search");
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(action!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right, size: 14, color: AppColors.textMuted),
              ],
            ),
          ),
      ],
    );
  }
}

// compact event list tile for the "all events" section

class _EventListTile extends StatelessWidget {
  const _EventListTile({required this.event});
  final Event event;

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('MMM d').format(event.startDate).toUpperCase();
    final timeLabel = DateFormat('h:mm a').format(event.startDate);

    return GestureDetector(
      onTap: () => context.push(Routes.eventDetail(event.id)),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderColor),
        ),
        child: Row(
          children: [
            // date block
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: AppColors.low,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(dateLabel.split(' ').first, style: GoogleFonts.jetBrainsMono(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.coral, letterSpacing: 0.5)),
                  Text(dateLabel.split(' ').last, style: GoogleFonts.spaceGrotesk(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.1)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // event info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: -0.2, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          event.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.access_time, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 3),
                      Text(timeLabel, style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // price badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: event.isFree ? AppColors.mint : AppColors.low,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                event.isFree ? 'Free' : event.priceDisplay,
                style: GoogleFonts.jetBrainsMono(fontSize: 9.5, fontWeight: FontWeight.w700, color: event.isFree ? AppColors.success : AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// empty state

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
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: AppColors.low,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.explore_outlined, size: 32, color: AppColors.textMuted),
            ),
            const SizedBox(height: 18),
            Text(
              'Nothing here yet',
              style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              'Events from organizers will show up here\nonce they go live.',
              textAlign: TextAlign.center,
              style: GoogleFonts.cormorantGaramond(fontSize: 15, fontStyle: FontStyle.italic, color: AppColors.textMuted, height: 1.5),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: onRefresh,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
                decoration: BoxDecoration(color: AppColors.deep, borderRadius: BorderRadius.circular(10)),
                child: const Text('Refresh', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
