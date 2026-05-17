import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/features/volunteer/domain/models/volunteer_shift.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/primary_button.dart';

/// Day-of brief — countdown, pre-shift checklist, emergency info, coordinator card.
class DayOfBriefScreen extends StatefulWidget {
  const DayOfBriefScreen({super.key, required this.shift});
  final VolunteerShift shift;

  @override
  State<DayOfBriefScreen> createState() => _DayOfBriefScreenState();
}

class _DayOfBriefScreenState extends State<DayOfBriefScreen> {
  final _checks = [
    _Check('Phone on, brightness up', 'notifications_active', 'done'),
    _Check('Picked up your lanyard at staff entrance', 'badge', 'done'),
    _Check('Briefed by coordinator at 7:45 AM', 'support_agent', 'done'),
    _Check('Scanner app authorized for event', 'qr_code_scanner', 'active'),
    _Check('Found your co-volunteers', 'groups', 'pending'),
  ];

  int get _doneCount => _checks.where((c) => c.status == 'done').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.navy),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Day-of brief', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            MonoLabel('REGISTRATION DESK · 8:00 AM', size: 9, color: AppColors.textMuted, tracking: 0.8),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // countdown hero
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.deep, AppColors.navy]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const MonoLabel('● TODAY · DAY OF EVENT', size: 10, color: AppColors.gold, tracking: 1.0),
                  const SizedBox(height: 8),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: -0.5),
                      children: [
                        TextSpan(text: 'Doors open in '),
                        TextSpan(text: '22 minutes.', style: TextStyle(fontStyle: FontStyle.italic, color: AppColors.gold, fontFamily: 'serif')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      ['08:00', 'DOORS'],
                      ['09:00', 'KEYNOTE'],
                      ['12:00', 'OFF'],
                    ].map((s) => Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(color: Colors.white.withAlpha(20), borderRadius: BorderRadius.circular(10)),
                        child: Column(children: [
                          Text(s[0], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.4)),
                          MonoLabel(s[1], size: 9, color: Colors.white54),
                        ]),
                      ),
                    )).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // checklist
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Eyebrow('PRE-SHIFT CHECKLIST', color: AppColors.coral),
                MonoLabel('$_doneCount OF ${_checks.length}', size: 10, color: AppColors.textMuted),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderColor)),
              child: Column(
                children: _checks.asMap().entries.map((e) {
                  final i = e.key;
                  final c = e.value;
                  return Column(
                    children: [
                      if (i > 0) const Divider(height: 1, color: AppColors.borderColor),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                        child: Row(
                          children: [
                            Container(
                              width: 32, height: 32,
                              decoration: BoxDecoration(
                                color: c.status == 'done' ? AppColors.mint : c.status == 'active' ? AppColors.softCoral : AppColors.low,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Icon(
                                c.iconData,
                                size: 18,
                                color: c.status == 'done' ? const Color(0xFF166534) : c.status == 'active' ? AppColors.coral : AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(c.label, style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: c.status == 'active' ? FontWeight.w700 : FontWeight.w600,
                                color: c.status == 'pending' ? AppColors.textMuted : AppColors.textPrimary,
                              )),
                            ),
                            if (c.status == 'done')
                              const Icon(Icons.check_circle_rounded, size: 20, color: AppColors.success)
                            else if (c.status == 'active')
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(color: AppColors.softCoral, borderRadius: BorderRadius.circular(4)),
                                child: const Text('NOW', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: AppColors.coral)),
                              )
                            else
                              Container(
                                width: 18, height: 18,
                                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.borderColor, width: 2)),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // emergency card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.coral.withAlpha(16), borderRadius: BorderRadius.circular(14)),
              child: const Row(
                children: [
                  Icon(Icons.emergency_outlined, size: 20, color: AppColors.coral),
                  SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('If something breaks', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.textPrimary)),
                    SizedBox(height: 3),
                    Text('Tap "Manual code" in the scanner. Coordinator is on radio channel 3.', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.4)),
                  ])),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // coordinator card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderColor)),
              child: Row(
                children: [
                  Container(
                    width: 42, height: 42,
                    decoration: const BoxDecoration(color: AppColors.lavender, shape: BoxShape.circle),
                    child: const Icon(Icons.person_outline, size: 20, color: AppColors.navy),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Sarah Jenkins', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary)),
                      Text('Coordinator · on site', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ]),
                  ),
                  Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(color: AppColors.deep, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.call_outlined, size: 18, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(22, 12, 22, MediaQuery.of(context).padding.bottom + 16),
        child: PrimaryButton(
          label: 'Open scanner',
          icon: const Icon(Icons.qr_code_scanner, size: 16, color: Colors.white),
          onPressed: () => context.push(Routes.scanner),
        ),
      ),
    );
  }
}

class _Check {
  const _Check(this.label, this.iconName, this.status);
  final String label, iconName, status;

  IconData get iconData {
    switch (iconName) {
      case 'badge': return Icons.badge_outlined;
      case 'support_agent': return Icons.support_agent_outlined;
      case 'qr_code_scanner': return Icons.qr_code_scanner;
      case 'groups': return Icons.groups_outlined;
      default: return Icons.notifications_active_outlined;
    }
  }
}
