import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/features/events/domain/models/event.dart';
import 'package:sansaar_mobile/features/events/presentation/providers/events_provider.dart';
import 'package:sansaar_mobile/features/saved/presentation/providers/saved_events_provider.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/loading_widget.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  static const _imgs = [
    'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=400&q=70',
    'https://images.unsplash.com/photo-1519671482749-fd09be7ccebf?w=400&q=70',
    'https://images.unsplash.com/photo-1556761175-5973dc0f32e7?w=400&q=70',
    'https://images.unsplash.com/photo-1505373877841-8d25f7d46678?w=400&q=70',
    'https://images.unsplash.com/photo-1475721027785-f74eccf877e2?w=400&q=70',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedIds = ref.watch(savedEventsProvider).valueOrNull ?? {};
    final allEventsAsync = ref.watch(publicEventsProvider((search: null, isFree: null)));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: allEventsAsync.when(
          loading: () => const LoadingWidget(),
          error: (e, _) => Center(child: Text(e.toString())),
          data: (allEvents) {
            final saved = allEvents
                .where((e) => savedIds.contains(e.id))
                .toList();

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        const Expanded(child: Display('Saved', size: 28)),
                        MonoLabel(
                          '${saved.length} EVENT${saved.length == 1 ? '' : 'S'}',
                          size: 11, color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(22, 4, 22, 0),
                    child: Text("Events you've bookmarked for later.",
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textMuted,
                          fontStyle: FontStyle.italic,
                        )),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 0, 16),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChip(
                              label: 'All', icon: Icons.grid_view_rounded, active: true),
                          const SizedBox(width: 8),
                          _FilterChip(label: 'Lists', icon: Icons.folder_outlined),
                          const SizedBox(width: 8),
                          _FilterChip(label: '+ New list', icon: Icons.add),
                        ],
                      ),
                    ),
                  ),
                ),
                if (saved.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 72, height: 72,
                              decoration: BoxDecoration(
                                  color: AppColors.low, shape: BoxShape.circle),
                              child: const Icon(Icons.bookmark_outline,
                                  size: 30, color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 16),
                            const Display('Nothing saved yet', size: 18),
                            const SizedBox(height: 8),
                            const SerifItalic(
                              'Tap the bookmark on any event to save it here.',
                              size: 13,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _SavedCard(
                            event: saved[i],
                            imageUrl: _imgs[i % _imgs.length],
                            onUnsave: () =>
                                ref.read(savedEventsProvider.notifier).toggle(saved[i].id),
                          ),
                        ),
                        childCount: saved.length,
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.icon, this.active = false});
  final String label;
  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: active ? AppColors.deep : AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: active ? null : Border.all(color: AppColors.borderColor),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: active ? Colors.white : AppColors.textMuted),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.textPrimary,
            )),
      ]),
    );
  }
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({
    required this.event,
    required this.imageUrl,
    required this.onUnsave,
  });
  final Event event;
  final String imageUrl;
  final VoidCallback onUnsave;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d').format(event.startDate).toUpperCase();
    return GestureDetector(
      onTap: () => context.push(Routes.eventDetail(event.id)),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: imageUrl,
                  width: 110,
                  height: 120,
                  fit: BoxFit.cover,
                  placeholder: (_, __) =>
                      Container(width: 110, height: 120, color: AppColors.low),
                  errorWidget: (_, __, ___) =>
                      Container(width: 110, height: 120, color: AppColors.low),
                ),
                Positioned(
                  top: 8, left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(240),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(dateStr,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: AppColors.deep,
                        )),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Eyebrow(event.location, color: AppColors.coral, dot: false),
                        const SizedBox(height: 3),
                        Text(event.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: AppColors.textPrimary,
                              height: 1.2,
                            )),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(event.priceDisplay,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                  color: AppColors.textPrimary,
                                )),
                            Text(
                              event.isAtCapacity
                                  ? 'Sold out'
                                  : '${event.spotsLeft} left',
                              style: TextStyle(
                                fontSize: 10,
                                color: event.isAtCapacity
                                    ? AppColors.coral
                                    : AppColors.textMuted,
                                fontWeight: event.isAtCapacity
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: onUnsave,
                          child: const Icon(Icons.bookmark_rounded,
                              size: 22, color: AppColors.deep),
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
