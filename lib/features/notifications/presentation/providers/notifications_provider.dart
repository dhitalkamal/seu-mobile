import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/features/notifications/data/notifications_repository.dart';
import 'package:sansaar_mobile/features/notifications/domain/models/notification_item.dart';

final notificationsProvider = FutureProvider<List<NotificationItem>>(
  (ref) => ref.read(notificationsRepositoryProvider).listMine(),
);

final unreadCountProvider = FutureProvider<int>(
  (ref) => ref.read(notificationsRepositoryProvider).unreadCount(),
);
