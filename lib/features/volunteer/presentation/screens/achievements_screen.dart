import 'package:flutter/material.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const earned = [
      _Badge(name: 'First shift', date: 'MAR 2025', icon: Icons.flag_outlined, color: AppColors.lavender, done: true),
      _Badge(name: '10 events', date: 'AUG 2025', icon: Icons.celebration_outlined, color: AppColors.peach, done: true),
      _Badge(name: 'Stage Master', date: 'OCT 2025', icon: Icons.theater_comedy_outlined, color: AppColors.softCoral, done: true),
      _Badge(name: '4.9★ club', date: 'JAN 2026', icon: Icons.star_outline, color: AppColors.mint, done: true),
    ];
    const inProgress = [
      _Badge(name: '100 hours', date: '68 / 100', icon: Icons.timer_outlined, color: AppColors.lavender, done: false, progress: 0.68),
      _Badge(name: 'Polyglot', date: '3 langs', icon: Icons.translate_outlined, color: AppColors.peach, done: false, progress: 0.33),
      _Badge(name: 'Mentor', date: '5 newbies', icon: Icons.school_outlined, color: AppColors.mint, done: false, progress: 0.20),
      _Badge(name: 'Patron 5×', date: '5 events', icon: Icons.workspace_premium_outlined, color: AppColors.softCoral, done: false, progress: 0.60),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.navy),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Achievements', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            MonoLabel('4 EARNED · 4 IN PROGRESS', size: 9, color: AppColors.textMuted, tracking: 0.8),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          // impact hero
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.gold, Color(0xFFF3C476)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  top: -10,
                  child: Icon(Icons.workspace_premium, size: 120, color: Colors.white.withAlpha(46)),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MonoLabel('● YOUR IMPACT', size: 10, color: Colors.white70, tracking: 1.0),
                    const SizedBox(height: 10),
                    const Text(
                      '42 hours given.',
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.8),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Across 8 events at 3 institutions. Top 12% of all volunteers.',
                      style: TextStyle(fontSize: 13, color: Color(0xCCFFFFFF), height: 1.4),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Eyebrow('EARNED · 4', color: AppColors.success),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.0,
            children: earned.map((b) => _BadgeCard(badge: b)).toList(),
          ),
          const SizedBox(height: 22),

          const Eyebrow('IN PROGRESS · 4', color: AppColors.textMuted),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.0,
            children: inProgress.map((b) => _BadgeCard(badge: b)).toList(),
          ),
        ],
      ),
    );
  }
}

class _Badge {
  const _Badge({required this.name, required this.date, required this.icon, required this.color, required this.done, this.progress});
  final String name;
  final String date;
  final IconData icon;
  final Color color;
  final bool done;
  final double? progress;
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge});
  final _Badge badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: badge.done ? badge.color : AppColors.low,
                  shape: BoxShape.circle,
                  border: badge.done ? null : Border.all(color: AppColors.borderColor, width: 2, style: BorderStyle.solid),
                ),
                child: Icon(badge.icon, size: 28, color: badge.done ? AppColors.deep : AppColors.textMuted),
              ),
              if (badge.done)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(color: AppColors.success, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                    child: const Icon(Icons.check, size: 13, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(badge.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary), textAlign: TextAlign.center),
          const SizedBox(height: 3),
          MonoLabel(badge.date.toUpperCase(), size: 9.5, color: AppColors.textMuted, tracking: 0.5),
          if (!badge.done && badge.progress != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: badge.progress,
                backgroundColor: AppColors.borderColor,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
                minHeight: 3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
