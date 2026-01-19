import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:sansaar_mobile/features/notifications/data/notifications_repository.dart';
import 'package:sansaar_mobile/features/notifications/domain/models/notification_item.dart';
import 'package:sansaar_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/app_error_widget.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/loading_widget.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifAsync = ref.watch(notificationsProvider);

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
            child: notifAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (notifs) {
                if (notifs.isEmpty) return const SizedBox.shrink();
                return GestureDetector(
                  onTap: () async {
                    await ref.read(notificationsRepositoryProvider).markAllRead();
                    ref.invalidate(notificationsProvider);
                  },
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
                );
              },
            ),
          ),
        ],
      ),
      body: notifAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => AppErrorWidget(
          message: e.toString().replaceFirst('Exception: ', ''),
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
        data: (notifs) {
          if (notifs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(color: AppColors.low, shape: BoxShape.circle),
                      child: const Icon(Icons.notifications_outlined, size: 28, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 16),
                    const Display('All caught up', size: 18),
                    const SizedBox(height: 8),
                    const SerifItalic('No notifications yet. Activity on your events will appear here.', size: 13, color: AppColors.textMuted),
                  ],
                ),
              ),
            );
          }

          final unread = notifs.where((n) => !n.isRead).toList();
          final read = notifs.where((n) => n.isRead).toList();

          return RefreshIndicator(
            color: AppColors.navy,
            onRefresh: () async => ref.invalidate(notificationsProvider),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                  child: MonoLabel(
                    '${unread.length} UNREAD · ${notifs.length} TOTAL',
                    size: 11, color: AppColors.textMuted,
                  ),
                ),
                if (unread.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 4, 22, 8),
                    child: const Eyebrow('NEW', color: AppColors.coral),
                  ),
                  ...unread.map((n) => _NotifRow(notif: n, ref: ref)),
                ],
                if (read.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 8),
                    child: const Eyebrow('EARLIER', color: AppColors.textMuted, dot: false),
                  ),
                  ...read.map((n) => _NotifRow(notif: n, ref: ref)),
                ],
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NotifRow extends StatelessWidget {
  const _NotifRow({required this.notif, required this.ref});
  final NotificationItem notif;
  final WidgetRef ref;

  IconData get _icon {
    switch (notif.notificationType) {
      case 'registration_confirmed': return Icons.how_to_reg_outlined;
      case 'waitlist_promoted': return Icons.trending_up;
      case 'event_reminder': return Icons.campaign_outlined;
      case 'password_changed': return Icons.lock_outline;
      case 'mfa_enabled': return Icons.security_outlined;
      case 'mfa_disabled': return Icons.security_outlined;
      case 'account_locked': return Icons.block_outlined;
      default: return Icons.notifications_outlined;
    }
  }

  Color get _badgeColor {
    switch (notif.notificationType) {
      case 'registration_confirmed': return AppColors.lavender;
      case 'waitlist_promoted': return AppColors.mint;
      case 'event_reminder': return AppColors.peach;
      case 'password_changed':
      case 'mfa_enabled':
      case 'mfa_disabled':
      case 'account_locked': return AppColors.softCoral;
      default: return AppColors.low;
    }
  }

  String _timeAgo() {
    final diff = DateTime.now().difference(notif.createdAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return DateFormat('MMM d').format(notif.createdAt);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (!notif.isRead) {
          await ref.read(notificationsRepositoryProvider).markRead(notif.id);
          ref.invalidate(notificationsProvider);
        }
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
        decoration: BoxDecoration(
          color: notif.isRead ? Colors.transparent : AppColors.coral.withAlpha(8),
          border: const Border(bottom: BorderSide(color: AppColors.borderColor)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 6, height: 6, margin: const EdgeInsets.only(top: 17, right: 10),
              decoration: BoxDecoration(
                color: notif.isRead ? Colors.transparent : AppColors.coral,
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: _badgeColor, borderRadius: BorderRadius.circular(11)),
              child: Icon(_icon, size: 20, color: AppColors.textSecondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(notif.title,
                            style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.2)),
                      ),
                      const SizedBox(width: 8),
                      Text(_timeAgo(), style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: AppColors.textMuted)),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(notif.message, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
