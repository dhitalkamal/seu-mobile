import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/features/volunteer/domain/models/volunteer_shift.dart';
import 'package:mobile/features/volunteer/presentation/providers/volunteer_provider.dart';
import 'package:mobile/features/volunteer/presentation/screens/my_shifts_screen.dart';
import 'package:mobile/features/volunteer/presentation/screens/volunteer_dashboard_screen.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:mobile/shared/widgets/loading_widget.dart';

class VolunteerHomeScreen extends ConsumerWidget {
  const VolunteerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;
    final shiftsAsync = ref.watch(myShiftsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.navy,
          onRefresh: () async => ref.invalidate(myShiftsProvider),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 100),
            children: [
              // header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const MonoLabel('VOLUNTEER MODE', size: 10, color: AppColors.coral, tracking: 1.2),
                        const SizedBox(height: 6),
                        Display(
                          user != null ? 'Hi ${user.firstName}' : 'Volunteer',
                          size: 28,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        user?.firstName.isNotEmpty == true ? user!.firstName[0].toUpperCase() : 'V',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // global stats computed from real shift data
              shiftsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (shifts) {
                  final completed = shifts.where((s) => s.isPast).toList();
                  double totalHours = 0;
                  for (final s in completed) {
                    totalHours += s.endsAt.difference(s.startsAt).inMinutes / 60;
                  }
                  final hoursStr = totalHours >= 1
                      ? '${totalHours.toStringAsFixed(0)}h'
                      : totalHours > 0
                          ? '${(totalHours * 60).toStringAsFixed(0)}m'
                          : '0h';

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderColor),
                    ),
                    child: Row(
                      children: [
                        _StatCell(value: hoursStr, label: 'HOURS', color: AppColors.lavender),
                        _Divider(),
                        _StatCell(value: '${shifts.length}', label: 'SHIFTS', color: AppColors.mint),
                        _Divider(),
                        _StatCell(
                          value: completed.isEmpty ? '0' : '${completed.length}',
                          label: 'DONE',
                          color: AppColors.peach,
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // certification / achievements card
              shiftsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (shifts) {
                  final completed = shifts.where((s) => s.isPast).length;
                  const goal = 5;
                  final progress = (completed / goal).clamp(0.0, 1.0);

                  return GestureDetector(
                    onTap: () => context.push(Routes.achievements),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFF3D6), Color(0xFFFFEDD5)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.gold.withAlpha(80)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(180),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.workspace_premium_outlined, size: 24, color: AppColors.gold),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  completed >= goal ? 'Certificate earned!' : 'Volunteer Certificate',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.deep,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  completed >= goal
                                      ? 'You completed $completed shifts'
                                      : '$completed of $goal shifts completed',
                                  style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    backgroundColor: Colors.white.withAlpha(180),
                                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.gold),
                                    minHeight: 4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.chevron_right, size: 18, color: AppColors.gold),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 22),

              // shifts section
              shiftsAsync.when(
                loading: () => const SizedBox(height: 80, child: LoadingWidget()),
                error: (_, _) => const SizedBox.shrink(),
                data: (shifts) {
                  final upcoming = shifts.where((s) => s.startsAt.isAfter(DateTime.now())).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (upcoming.isNotEmpty) ...[
                        const Eyebrow('NEXT SHIFT', color: AppColors.coral),
                        const SizedBox(height: 12),
                        _NextShiftHero(shift: upcoming.first),
                        const SizedBox(height: 22),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Eyebrow('ALL SHIFTS', color: AppColors.textMuted, dot: false),
                          // navigate to the dedicated my-shifts screen
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const MyShiftsScreen()),
                            ),
                            child: const Text(
                              'View all',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.navy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${shifts.length} total',
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 12),
                      if (shifts.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderColor),
                          ),
                          child: const Center(
                            child: SerifItalic(
                              'No shifts assigned yet. Apply through an event.',
                              size: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                        )
                      else
                        ...shifts.map((s) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ShiftRow(shift: s),
                        )),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.value, required this.label, required this.color});
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: AppColors.deep,
              ),
            ),
            const SizedBox(height: 2),
            MonoLabel(label, size: 8.5, color: AppColors.textMuted, tracking: 0.5),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 1);
}

class _NextShiftHero extends StatelessWidget {
  const _NextShiftHero({required this.shift});
  final VolunteerShift shift;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEE, MMM d').format(shift.startsAt);
    final startT = DateFormat('h:mm a').format(shift.startsAt);
    final endT = DateFormat('h:mm a').format(shift.endsAt);

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => VolunteerDashboardScreen(shift: shift)),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.deep, AppColors.navy],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.deep.withAlpha(60),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const MonoLabel('YOUR NEXT SHIFT', size: 9.5, color: AppColors.gold, tracking: 1.1),
                const Spacer(),
                if (shift.isToday)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.coral,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'TODAY',
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1, color: Colors.white),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              shift.description ?? "Volunteer",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_outlined, size: 13, color: Colors.white60),
                  const SizedBox(width: 6),
                  Text(
                    '$dateStr  $startT to $endT',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  const Spacer(),
                  const Icon(Icons.place_outlined, size: 13, color: Colors.white60),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      shift.location ?? "TBD",
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.qr_code_scanner, size: 15, color: AppColors.deep),
                        SizedBox(width: 6),
                        Text(
                          'Open scanner',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.deep),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(20),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.chevron_right, size: 18, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShiftRow extends StatelessWidget {
  const _ShiftRow({required this.shift});
  final VolunteerShift shift;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d').format(shift.startsAt);
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => VolunteerDashboardScreen(shift: shift)),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: shift!.isPast ? AppColors.mint : AppColors.peach,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.event_available_outlined,
                size: 20,
                color: shift!.isPast ? const Color(0xFF166534) : const Color(0xFF92400E),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shift.description ?? "Volunteer",
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  MonoLabel(
                    '$dateStr  ${shift.location}',
                    size: 10,
                    color: AppColors.textMuted,
                    tracking: 0.5,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
