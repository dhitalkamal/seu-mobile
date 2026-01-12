import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';

/// Live event shell — shown day-of, with now-playing card, schedule, quick access.
class LiveEventScreen extends StatelessWidget {
  const LiveEventScreen({super.key, required this.eventTitle});
  final String eventTitle;

  static const _heroUrl = 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800&q=80';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                SizedBox(
                  height: 200,
                  child: CachedNetworkImage(imageUrl: _heroUrl, fit: BoxFit.cover, width: double.infinity,
                    color: AppColors.deep.withAlpha(127), colorBlendMode: BlendMode.darken),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppColors.deep.withAlpha(127), AppColors.background],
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
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 38, height: 38,
                          decoration: BoxDecoration(color: Colors.black.withAlpha(90), borderRadius: BorderRadius.circular(11)),
                          child: const Icon(Icons.arrow_back, size: 20, color: Colors.white),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: AppColors.coral.withAlpha(240), borderRadius: BorderRadius.circular(999)),
                        child: const Row(
                          children: [
                            Icon(Icons.circle, size: 7, color: Colors.white),
                            SizedBox(width: 5),
                            Text('LIVE NOW', style: TextStyle(fontFamily: 'monospace', fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: Colors.white)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 18,
                  left: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MonoLabel('● ALBRIGHT INSTITUTE · DAY OF', size: 10, color: Colors.white60, tracking: 0.8),
                      const SizedBox(height: 6),
                      Text(eventTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(18),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // now playing card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.deep, AppColors.navy]),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MonoLabel('● NOW · UNTIL 10:30', size: 10, color: AppColors.gold, tracking: 1.0),
                      const SizedBox(height: 8),
                      const Text('Opening keynote', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.4)),
                      const Text('Dr. Lila Anand · IBM Research', style: TextStyle(fontSize: 12.5, color: Colors.white60)),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: 0.58,
                          backgroundColor: Colors.white.withAlpha(38),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
                          minHeight: 5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          MonoLabel('09:00 · STARTED', size: 10, color: Colors.white54),
                          MonoLabel('20 MIN LEFT', size: 10, color: Colors.white54),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // quick access grid
                Row(
                  children: [
                    _QuickTile(icon: Icons.map_outlined, title: 'Find me', sub: 'East Atrium · Row F'),
                    const SizedBox(width: 8),
                    _QuickTile(icon: Icons.wc_outlined, title: 'Restrooms', sub: '60 sec walk'),
                    const SizedBox(width: 8),
                    _QuickTile(icon: Icons.restaurant_outlined, title: 'Lunch', sub: 'From 12:30'),
                  ],
                ),
                const SizedBox(height: 22),

                // schedule
                const Eyebrow("TODAY · WHAT'S NEXT", color: AppColors.gold),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderColor)),
                  child: Column(
                    children: [
                      _ScheduleRow(time: '09:00', title: 'Opening keynote · L. Anand', status: 'live'),
                      _ScheduleRow(time: '10:30', title: 'Workshop · Error correction', status: 'next'),
                      _ScheduleRow(time: '12:30', title: 'Lunch & networking', status: 'later'),
                      _ScheduleRow(time: '14:00', title: 'Panel · Industry adoption', status: 'later'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Q&A CTA
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withAlpha(20),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.gold.withAlpha(60)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.forum_outlined, size: 22, color: AppColors.gold),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Ask the speaker', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                          Text('Submit a Q for the panel', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        ]),
                      ),
                      const Icon(Icons.chevron_right, size: 20, color: AppColors.gold),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.icon, required this.title, required this.sub});
  final IconData icon;
  final String title, sub;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderColor)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppColors.navy),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            Text(sub, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.time, required this.title, required this.status});
  final String time, title, status;

  @override
  Widget build(BuildContext context) {
    final isLive = status == 'live';
    final isNext = status == 'next';
    final isLater = status == 'later';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: MonoLabel(time, size: 11, color: isLive ? AppColors.coral : AppColors.textMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: TextStyle(
              fontWeight: isNext ? FontWeight.w700 : FontWeight.w600,
              fontSize: 13,
              color: isLater ? AppColors.textMuted : AppColors.textPrimary,
            )),
          ),
          if (isLive) Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(color: AppColors.softCoral, borderRadius: BorderRadius.circular(4)),
            child: const Text('LIVE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.coral)),
          ),
          if (isNext) Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(4)),
            child: const Text('NEXT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.navy)),
          ),
        ],
      ),
    );
  }
}
