import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/events/domain/models/event.dart';
import 'package:mobile/features/events/presentation/providers/events_provider.dart';
import 'package:mobile/features/saved/presentation/providers/saved_events_provider.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/event_image.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:mobile/shared/widgets/loading_widget.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedIds = ref.watch(savedEventsProvider).valueOrNull ?? {};
    final allEventsAsync = ref.watch(publicEventsProvider((search: null, isFree: null, isOnline: null, organiserId: null)));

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
                // flat list only - no folder/list support yet
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 0, 16),
                    child: _FilterChip(
                      label: "All",
                      icon: Icons.grid_view_rounded,
                      active: true,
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
    required this.onUnsave,
  });
  final Event event;
  final VoidCallback onUnsave;

  @override
  Widget build(BuildContext context) {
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
                EventImage(
                  eventId: event.id,
                  imageUrl: event.coverImage,
                  width: 110,
                  height: 120,
                  eventTitle: event.title,
                ),
                Positioned(
                  top: 8, left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(240),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(event.dateDisplay,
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
