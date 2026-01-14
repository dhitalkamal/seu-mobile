import 'package:flutter/material.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _groups = [
    _Group('Today', [
      _Notif(Icons.how_to_reg_outlined, AppColors.lavender, 'Registration confirmed',
          'Quantum Computing Summit · Oct 12', '2m', true),
      _Notif(Icons.campaign_outlined, AppColors.peach, '24h until doors open',
          'Pack your QR ticket. East Atrium opens 8:30', '1h', true),
    ]),
    _Group('Yesterday', [
      _Notif(Icons.trending_up, AppColors.mint, 'Waitlist moved up',
          "You're #2 for Sustainability Gala", '1d', false),
      _Notif(Icons.favorite_border, AppColors.softCoral, 'Albright added new event',
          'Patron Symposium · Nov 22', '1d', false),
    ]),
    _Group('This week', [
      _Notif(Icons.paid_outlined, AppColors.mint, '\$30 promo applied',
          'EARLYBIRD saved on Quantum Summit', '2d', false),
      _Notif(Icons.star_outline, AppColors.peach, 'Rate your last event',
          'Spring Lecture · 2 minutes', '3d', false),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.navy),
        title: const Text('Notifications',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.borderColor),
              ),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.done_all, size: 13, color: AppColors.textMuted),
                SizedBox(width: 4),
                Text('Mark all', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
              ]),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 16),
            child: const MonoLabel('2 UNREAD · 8 TOTAL', size: 11, color: AppColors.textMuted),
          ),
          ..._groups.expand((g) => [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 8),
              child: Eyebrow(g.label, color: AppColors.textMuted, dot: false),
            ),
            ...g.items.map((n) => _NotifRow(notif: n)),
          ]),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _NotifRow extends StatelessWidget {
  const _NotifRow({required this.notif});
  final _Notif notif;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
      decoration: BoxDecoration(
        color: notif.unread ? AppColors.coral.withAlpha(8) : Colors.transparent,
        border: const Border(bottom: BorderSide(color: AppColors.borderColor)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // unread dot
          Container(
            width: 6, height: 6, margin: const EdgeInsets.only(top: 16, right: 10),
            decoration: BoxDecoration(
              color: notif.unread ? AppColors.coral : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
          // icon badge
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: notif.badgeColor, borderRadius: BorderRadius.circular(11)),
            child: Icon(notif.icon, size: 20, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 12),
          // text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(notif.title,
                          style: TextStyle(fontSize: 13.5, fontWeight: notif.unread ? FontWeight.w700 : FontWeight.w600, color: AppColors.textPrimary, letterSpacing: -0.2)),
                    ),
                    const SizedBox(width: 8),
                    Text(notif.time, style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: AppColors.textMuted)),
                  ],
                ),
                const SizedBox(height: 3),
                Text(notif.message, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Group {
  const _Group(this.label, this.items);
  final String label;
  final List<_Notif> items;
}

class _Notif {
  const _Notif(this.icon, this.badgeColor, this.title, this.message, this.time, this.unread);
  final IconData icon;
  final Color badgeColor;
  final String title, message, time;
  final bool unread;
}
