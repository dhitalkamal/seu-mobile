import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  static const _events = [
    _SavedEvent('Quantum Computing Summit', 'Albright', 'OCT 12', '\$184', '260 left', false, 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=400&q=70'),
    _SavedEvent('Modern Urban Design Lab', 'Hexford Trust', 'NOV 04', '\$120', '42 left', false, 'https://images.unsplash.com/photo-1556761175-5973dc0f32e7?w=400&q=70'),
    _SavedEvent('Climate Lecture Series', 'Praxis', 'NOV 12', 'Free', 'Open', false, 'https://images.unsplash.com/photo-1505373877841-8d25f7d46678?w=400&q=70'),
    _SavedEvent('Patron Symposium', 'Albright', 'NOV 22', '\$420', '24 left', true, 'https://images.unsplash.com/photo-1556761175-b413da4baf72?w=400&q=70'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Expanded(child: Display('Saved', size: 28)),
                    const MonoLabel('4 EVENTS · 2 LISTS', size: 11, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(22, 4, 22, 0),
                child: Text("Events you've bookmarked for later.",
                    style: TextStyle(fontSize: 13.5, color: AppColors.textMuted, fontStyle: FontStyle.italic)),
              ),
            ),
            // filter chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 0, 16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(label: 'All', icon: Icons.grid_view_rounded, active: true),
                      const SizedBox(width: 8),
                      _FilterChip(label: 'Lists', icon: Icons.folder_outlined),
                      const SizedBox(width: 8),
                      _FilterChip(label: '+ New list', icon: Icons.add),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SavedCard(event: _events[i]),
                  ),
                  childCount: _events.length,
                ),
              ),
            ),
          ],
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
        Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: active ? Colors.white : AppColors.textPrimary)),
      ]),
    );
  }
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({required this.event});
  final _SavedEvent event;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          // left photo with date badge
          Stack(
            children: [
              CachedNetworkImage(
                imageUrl: event.imageUrl, width: 110, height: 120, fit: BoxFit.cover,
                placeholder: (_, __) => Container(width: 110, height: 120, color: AppColors.low),
                errorWidget: (_, __, ___) => Container(width: 110, height: 120, color: AppColors.low),
              ),
              Positioned(
                top: 8, left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(color: Colors.white.withAlpha(240), borderRadius: BorderRadius.circular(5)),
                  child: Text(event.date, style: const TextStyle(fontFamily: 'monospace', fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: AppColors.deep)),
                ),
              ),
            ],
          ),
          // right content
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
                      Eyebrow(event.institution, color: AppColors.coral, dot: false),
                      const SizedBox(height: 3),
                      Text(event.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: -0.2, color: AppColors.textPrimary, height: 1.2)),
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
                          Text(event.price, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: AppColors.textPrimary)),
                          Text(event.spots, style: TextStyle(fontSize: 10, color: event.lowSpots ? AppColors.coral : AppColors.textMuted, fontWeight: event.lowSpots ? FontWeight.w700 : FontWeight.w500)),
                        ],
                      ),
                      const Icon(Icons.bookmark_rounded, size: 22, color: AppColors.deep),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedEvent {
  const _SavedEvent(this.title, this.institution, this.date, this.price, this.spots, this.lowSpots, this.imageUrl);
  final String title, institution, date, price, spots, imageUrl;
  final bool lowSpots;
}
