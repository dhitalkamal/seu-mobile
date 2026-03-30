import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/volunteer/domain/models/volunteer_shift.dart';
import 'package:mobile/features/volunteer/presentation/providers/volunteer_provider.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:mobile/shared/widgets/loading_widget.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shiftsAsync = ref.watch(myShiftsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.navy),
        title: const Text(
          'Achievements',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: shiftsAsync.when(
        loading: () => const LoadingWidget(),
        error: (_, _) => const Center(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: SerifItalic(
              'Unable to load your achievements right now.',
              size: 14,
              color: AppColors.textMuted,
            ),
          ),
        ),
        data: (shifts) => _AchievementsBody(shifts: shifts),
      ),
    );
  }
}

class _AchievementsBody extends StatelessWidget {
  const _AchievementsBody({required this.shifts});
  final List<VolunteerShift> shifts;

  @override
  Widget build(BuildContext context) {
    final completed = shifts.where((s) => s.status == 'completed').toList();
    double totalHours = 0;
    for (final s in completed) {
      totalHours += s.endTime.difference(s.startTime).inMinutes / 60;
    }
    final uniqueEvents = completed.map((s) => s.eventId).toSet().length;

    // Build milestone badges from real data
    final earned = <_Badge>[];
    final inProgress = <_Badge>[];

    // First shift badge
    if (completed.isNotEmpty) {
      earned.add(_Badge(
        name: 'First Shift',
        detail: 'Completed',
        icon: Icons.flag_outlined,
        color: AppColors.lavender,
        done: true,
      ));
    } else {
      inProgress.add(_Badge(
        name: 'First Shift',
        detail: '0 / 1',
        icon: Icons.flag_outlined,
        color: AppColors.lavender,
        done: false,
        progress: 0.0,
      ));
    }

    // 5 shifts milestone
    if (completed.length >= 5) {
      earned.add(_Badge(
        name: '5 Shifts',
        detail: 'Certified',
        icon: Icons.workspace_premium_outlined,
        color: AppColors.mint,
        done: true,
      ));
    } else {
      inProgress.add(_Badge(
        name: '5 Shifts',
        detail: '${completed.length} / 5',
        icon: Icons.workspace_premium_outlined,
        color: AppColors.mint,
        done: false,
        progress: (completed.length / 5).clamp(0.0, 1.0),
      ));
    }

    // 10 events milestone
    if (uniqueEvents >= 10) {
      earned.add(_Badge(
        name: '10 Events',
        detail: '$uniqueEvents events',
        icon: Icons.celebration_outlined,
        color: AppColors.peach,
        done: true,
      ));
    } else {
      inProgress.add(_Badge(
        name: '10 Events',
        detail: '$uniqueEvents / 10',
        icon: Icons.celebration_outlined,
        color: AppColors.peach,
        done: false,
        progress: (uniqueEvents / 10).clamp(0.0, 1.0),
      ));
    }

    // 100 hours milestone
    if (totalHours >= 100) {
      earned.add(_Badge(
        name: '100 Hours',
        detail: '${totalHours.toStringAsFixed(0)}h',
        icon: Icons.timer_outlined,
        color: AppColors.softCoral,
        done: true,
      ));
    } else {
      inProgress.add(_Badge(
        name: '100 Hours',
        detail: '${totalHours.toStringAsFixed(0)} / 100h',
        icon: Icons.timer_outlined,
        color: AppColors.softCoral,
        done: false,
        progress: (totalHours / 100).clamp(0.0, 1.0),
      ));
    }

    final hoursStr = totalHours >= 1
        ? '${totalHours.toStringAsFixed(0)} hours given.'
        : 'Your journey begins here.';

    return ListView(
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
                  Text(
                    hoursStr,
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.8),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    completed.isEmpty
                        ? 'Complete volunteer shifts to start earning achievements.'
                        : 'Across $uniqueEvents event${uniqueEvents == 1 ? '' : 's'} · ${completed.length} shift${completed.length == 1 ? '' : 's'} completed.',
                    style: const TextStyle(fontSize: 13, color: Color(0xCCFFFFFF), height: 1.4),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        if (earned.isNotEmpty) ...[
          Eyebrow('EARNED · ${earned.length}', color: AppColors.success),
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
        ],

        if (inProgress.isNotEmpty) ...[
          Eyebrow('IN PROGRESS · ${inProgress.length}', color: AppColors.textMuted),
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
      ],
    );
  }
}

class _Badge {
  const _Badge({
    required this.name,
    required this.detail,
    required this.icon,
    required this.color,
    required this.done,
    this.progress,
  });
  final String name;
  final String detail;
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
                  border: badge.done ? null : Border.all(color: AppColors.borderColor, width: 2),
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
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.check, size: 13, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            badge.name,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 3),
          MonoLabel(badge.detail.toUpperCase(), size: 9.5, color: AppColors.textMuted, tracking: 0.5),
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
