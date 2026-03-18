import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/volunteer/domain/models/volunteer_shift.dart';
import 'package:mobile/features/volunteer/presentation/providers/volunteer_provider.dart';
import 'package:mobile/features/volunteer/presentation/screens/day_of_brief_screen.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:mobile/shared/widgets/loading_widget.dart';
import 'package:mobile/shared/widgets/primary_button.dart';
import 'package:url_launcher/url_launcher.dart';

class VolunteerDashboardScreen extends ConsumerStatefulWidget {
  const VolunteerDashboardScreen({super.key, required this.shift});

  final VolunteerShift shift;

  @override
  ConsumerState<VolunteerDashboardScreen> createState() => _VolunteerDashboardScreenState();
}

class _VolunteerDashboardScreenState extends ConsumerState<VolunteerDashboardScreen> {
  final _checklist = <String, bool>{
    'Briefing received': false,
    'Uniform / badge collected': false,
    'Station ready': false,
    'Scanner tested': false,
    'Coordinator confirmed': false,
  };

  /// Launch a phone call to the coordinator's number.
  Future<void> _callCoordinator(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shift = widget.shift;
    final statsAsync = ref.watch(eventCheckInStatsProvider(shift.eventId));
    final dateStr = DateFormat('EEEE, MMM d').format(shift.startTime);
    final startT = DateFormat('h:mm a').format(shift.startTime);
    final endT = DateFormat('h:mm a').format(shift.endTime);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // navy hero header
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.deep, AppColors.navy],
                ),
              ),
              padding: EdgeInsets.fromLTRB(22, MediaQuery.of(context).padding.top + 16, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(20),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.arrow_back, size: 18, color: Colors.white),
                        ),
                      ),
                      const Spacer(),
                      if (shift.isToday)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.coral,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.circle, size: 7, color: Colors.white),
                              SizedBox(width: 5),
                              Text(
                                'TODAY',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const MonoLabel('SHIFT', size: 10, color: AppColors.gold, tracking: 1.2),
                  const SizedBox(height: 8),
                  Text(
                    shift.role,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 18),
                  // shift info pills
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoPill(icon: Icons.event_outlined, label: dateStr),
                      _InfoPill(icon: Icons.schedule_outlined, label: '$startT to $endT'),
                      _InfoPill(icon: Icons.place_outlined, label: shift.location),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // live check-in stats
                const SizedBox(height: 4),
                Eyebrow('LIVE CHECK-IN', color: AppColors.coral),
                const SizedBox(height: 12),
                statsAsync.when(
                  loading: () => const SizedBox(height: 80, child: LoadingWidget()),
                  error: (_, __) => Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderColor),
                    ),
                    child: const Center(
                      child: Text(
                        'Check-in stats unavailable',
                        style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                      ),
                    ),
                  ),
                  data: (stats) => _StatsCard(stats: stats),
                ),
                const SizedBox(height: 22),

                // coordinator contact
                Eyebrow('COORDINATOR', color: AppColors.textMuted, dot: false),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.lavender,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.person_outline, size: 20, color: AppColors.navy),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shift.coordinatorName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              shift.coordinatorPhone,
                              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      // tapping this button dials the coordinator
                      GestureDetector(
                        onTap: () => _callCoordinator(shift.coordinatorPhone),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.mint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.phone_outlined, size: 18, color: Color(0xFF166534)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // day-of brief button
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DayOfBriefScreen(shift: shift),
                    ),
                  ),
                  icon: const Icon(Icons.assignment_outlined, size: 16),
                  label: const Text('Day-of brief'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    side: const BorderSide(color: AppColors.borderColor),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 16),

                // day-of checklist
                Eyebrow('DAY-OF CHECKLIST', color: AppColors.textMuted, dot: false),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderColor),
                  ),
                  child: Column(
                    children: _checklist.entries.toList().asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      final isLast = idx == _checklist.length - 1;
                      return Column(
                        children: [
                          InkWell(
                            onTap: () => setState(() => _checklist[item.key] = !item.value),
                            borderRadius: isLast
                                ? const BorderRadius.vertical(bottom: Radius.circular(14))
                                : BorderRadius.zero,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                              child: Row(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: item.value ? AppColors.navy : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: item.value ? AppColors.navy : AppColors.borderColor,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: item.value
                                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      item.key,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                        color: item.value ? AppColors.textMuted : AppColors.textPrimary,
                                        decoration: item.value ? TextDecoration.lineThrough : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (!isLast)
                            const Divider(height: 1, indent: 50, color: AppColors.borderColor),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 22),

                // scan CTA
                PrimaryButton(
                  label: 'Open QR Scanner',
                  icon: const Icon(Icons.qr_code_scanner, size: 18, color: Colors.white),
                  onPressed: () => context.push(Routes.scanner),
                ),
                const SizedBox(height: 30),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white70),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats});
  final CheckInStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _StatBox(value: stats.total.toString(), label: 'REGISTERED', color: AppColors.lavender),
              const SizedBox(width: 10),
              _StatBox(value: stats.checkedIn.toString(), label: 'CHECKED IN', color: AppColors.mint),
              const SizedBox(width: 10),
              _StatBox(value: stats.remaining.toString(), label: 'REMAINING', color: AppColors.peach),
            ],
          ),
          const SizedBox(height: 14),
          // progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: stats.progress,
              backgroundColor: AppColors.low,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.navy),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: MonoLabel(
              '${(stats.progress * 100).toStringAsFixed(0)}% checked in',
              size: 10,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.value, required this.label, required this.color});
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: AppColors.deep,
              ),
            ),
            const SizedBox(height: 3),
            MonoLabel(label, size: 8.5, color: AppColors.textMuted, tracking: 0.6),
          ],
        ),
      ),
    );
  }
}
