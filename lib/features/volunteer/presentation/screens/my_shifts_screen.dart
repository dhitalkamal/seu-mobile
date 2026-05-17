import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:sansaar_mobile/features/volunteer/domain/models/volunteer_shift.dart';
import 'package:sansaar_mobile/features/volunteer/presentation/providers/volunteer_provider.dart';
import 'package:sansaar_mobile/features/volunteer/presentation/screens/volunteer_dashboard_screen.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/app_error_widget.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/loading_widget.dart';

class MyShiftsScreen extends ConsumerWidget {
  const MyShiftsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shiftsAsync = ref.watch(myShiftsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.navy),
        title: const Display('My Shifts', size: 22),
      ),
      body: shiftsAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => AppErrorWidget(
          message: e.toString().replaceFirst('Exception: ', ''),
          onRetry: () => ref.invalidate(myShiftsProvider),
        ),
        data: (shifts) {
          if (shifts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.low,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(Icons.event_available_outlined, size: 32, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 18),
                    const Display('No shifts yet', size: 20),
                    const SizedBox(height: 8),
                    const SerifItalic(
                      'You have no volunteer shifts assigned. Apply for a shift through an event.',
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            );
          }

          final upcoming = shifts.where((s) => s.startTime.isAfter(DateTime.now())).toList();
          final past = shifts.where((s) => !s.startTime.isAfter(DateTime.now())).toList();

          return RefreshIndicator(
            color: AppColors.navy,
            onRefresh: () async => ref.invalidate(myShiftsProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (upcoming.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Eyebrow('UPCOMING · ${upcoming.length}', color: AppColors.coral),
                  ),
                  ...upcoming.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ShiftCard(shift: s),
                  )),
                ],
                if (past.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
                    child: Eyebrow('PAST · ${past.length}', color: AppColors.textMuted),
                  ),
                  ...past.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ShiftCard(shift: s, dimmed: true),
                  )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ShiftCard extends StatelessWidget {
  const _ShiftCard({required this.shift, this.dimmed = false});

  final VolunteerShift shift;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEE, MMM d').format(shift.startTime);
    final startT = DateFormat('h:mm a').format(shift.startTime);
    final endT = DateFormat('h:mm a').format(shift.endTime);
    final isToday = shift.isToday;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => VolunteerDashboardScreen(shift: shift),
      )),
      child: Container(
        decoration: BoxDecoration(
          color: dimmed ? AppColors.low : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderColor),
          boxShadow: isToday
              ? [BoxShadow(color: AppColors.navy.withAlpha(30), blurRadius: 20, offset: const Offset(0, 8))]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // status stripe
            Container(
              height: 3,
              color: shift.isConfirmed ? AppColors.success : AppColors.gold,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Eyebrow(
                          '${isToday ? "TODAY" : dateStr.toUpperCase()} · $startT – $endT',
                          color: isToday ? AppColors.coral : AppColors.textMuted,
                          dot: isToday,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: shift.isConfirmed ? AppColors.mint : AppColors.peach,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          shift.status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: shift.isConfirmed ? const Color(0xFF166534) : const Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    shift.role,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 13, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          shift.location,
                          style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.badge_outlined, size: 13, color: AppColors.textMuted),
                            const SizedBox(width: 4),
                            Text(
                              shift.coordinatorName,
                              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
