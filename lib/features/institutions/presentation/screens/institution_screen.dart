import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/events/presentation/providers/events_provider.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/event_image.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';

/// Organization / organiser profile screen.
/// Shows the org name, initial avatar, and a list of their published events
/// fetched via the events API filtered by organiser_id.
class InstitutionScreen extends ConsumerWidget {
  const InstitutionScreen({super.key, this.name, this.organiserId});
  final String? name;
  final String? organiserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = organiserId != null
        ? ref.watch(publicEventsProvider((search: null, isFree: null, isOnline: null, organiserId: organiserId)))
        : null;

    final initial = name != null && name!.isNotEmpty ? name![0].toUpperCase() : 'O';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Container(
                  height: 200,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.deep, AppColors.navy],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 1.0],
                        colors: [const Color(0x66000518), AppColors.background],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 18,
                  right: 18,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _BlurBtn(icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
                      _BlurBtn(icon: Icons.share_outlined, onTap: () {}),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.translate(
                    offset: const Offset(0, -42),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // org avatar with initial letter
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.black.withAlpha(30), blurRadius: 24, offset: const Offset(0, 8))],
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(17),
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(colors: [AppColors.deep, AppColors.navy]),
                              ),
                              child: Center(
                                child: Text(
                                  initial,
                                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -1),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Display(name ?? 'Organization', size: 24),
                        const SizedBox(height: 6),
                        const Text(
                          'Event organiser',
                          style: TextStyle(fontSize: 14, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),

                  // events by this organiser
                  const Eyebrow('EVENTS', color: AppColors.gold),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // event list from API
          if (eventsAsync == null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderColor),
                  ),
                  child: const Center(
                    child: Text('No organiser information available.', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                  ),
                ),
              ),
            )
          else
            eventsAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(strokeWidth: 2))),
              ),
              error: (_, __) => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 22),
                  child: Text('Could not load events.', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                ),
              ),
              data: (events) {
                if (events.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderColor),
                        ),
                        child: const Center(
                          child: Text('No events published yet.', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                        ),
                      ),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final ev = events[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.borderColor),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                                  child: SizedBox(
                                    width: 90,
                                    height: 80,
                                    child: EventImage(eventId: ev.id, imageUrl: ev.coverImage, height: 80, eventTitle: ev.title),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(ev.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                                        const SizedBox(height: 3),
                                        Text('${ev.dateTimeDisplay} · ${ev.location}', maxLines: 1, overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                                        const SizedBox(height: 3),
                                        Text('${ev.registeredCount} registered', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: events.length,
                    ),
                  ),
                );
              },
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _BlurBtn extends StatelessWidget {
  const _BlurBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(90),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 20, color: Colors.white),
      ),
    );
  }
}
