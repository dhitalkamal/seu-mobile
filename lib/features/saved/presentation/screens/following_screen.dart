import 'package:flutter/material.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';

/// Followed institutions list with new-event indicators.
class FollowingScreen extends StatelessWidget {
  const FollowingScreen({super.key});

  static const _institutions = [
    ['Albright Institute', 'Research & Policy', '4 upcoming', true, AppColors.deep],
    ['Hexford Trust', 'Architecture & Heritage', '2 upcoming', false, AppColors.coral],
    ['Praxis Academy', 'Climate & Sustainability', '6 upcoming', true, AppColors.gold],
    ['Cambridge Open', 'Open lectures', '8 upcoming', false, AppColors.navy],
  ];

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
            Text('Following', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            MonoLabel('4 INSTITUTIONS', size: 9, color: AppColors.textMuted, tracking: 0.8),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // new events banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.borderColor)),
            child: Row(
              children: [
                const Icon(Icons.campaign_outlined, size: 20, color: AppColors.coral),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('New events from 2 institutions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.textPrimary)),
                    SizedBox(height: 2),
                    Text("Tap an institution to see what's new.", style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                  ]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          ..._institutions.map((inst) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _InstitutionRow(
              name: inst[0] as String,
              category: inst[1] as String,
              events: inst[2] as String,
              hasNew: inst[3] as bool,
              color: inst[4] as Color,
            ),
          )),

          // discover more
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderColor, style: BorderStyle.solid),
              color: AppColors.surface,
            ),
            child: const Row(
              children: [
                Icon(Icons.search, size: 22, color: AppColors.navy),
                SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Discover more institutions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary)),
                    Text('34 hosting events near you', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                  ]),
                ),
                Icon(Icons.arrow_forward, size: 18, color: AppColors.navy),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InstitutionRow extends StatelessWidget {
  const _InstitutionRow({required this.name, required this.category, required this.events, required this.hasNew, required this.color});
  final String name, category, events;
  final bool hasNew;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderColor)),
      child: Row(
        children: [
          Container(
            width: 54, height: 54,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(13)),
            child: Center(child: Text(name[0], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.5))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(name, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, letterSpacing: -0.2, color: AppColors.textPrimary)),
                  if (hasNew) ...[
                    const SizedBox(width: 6),
                    Container(width: 7, height: 7, decoration: const BoxDecoration(color: AppColors.coral, shape: BoxShape.circle)),
                  ],
                ]),
                const SizedBox(height: 2),
                Text(category, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                const SizedBox(height: 4),
                Eyebrow('● $events${hasNew ? ' · NEW' : ''}', color: hasNew ? AppColors.coral : AppColors.textMuted, dot: false),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
