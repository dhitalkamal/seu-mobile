import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/features/notifications/domain/models/notification_item.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.read(apiClientProvider)),
);

class NotificationsRepository {
  const NotificationsRepository(this._dio);
  final Dio _dio;

  Future<List<NotificationItem>> listMine() async {
    try {
      final res = await _dio.get('/notification/api/v1/notifications/');
      final raw = res.data['data'];
      final list = raw is List ? raw : (raw is Map ? raw['results'] ?? [] : []);
      return (list as List).map((e) => NotificationItem.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<int> unreadCount() async {
    try {
      final res = await _dio.get('/notification/api/v1/notifications/unread-count/');
      return (res.data['data']?['count'] as int?) ?? 0;
    } on DioException catch (_) {
      return 0;
    }
  }

  Future<void> markRead(String id) async {
    try {
      await _dio.post('/notification/api/v1/notifications/$id/read/');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> markAllRead() async {
    try {
      await _dio.post('/notification/api/v1/notifications/mark-all-read/');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Register an FCM device token with the notification service.
  Future<void> registerDeviceToken(String token, String platform) async {
    try {
      await _dio.post(
        '/notification/api/v1/device-tokens/',
        data: {'token': token, 'platform': platform},
      );
    } on DioException catch (_) {
      // swallow — token registration is best-effort
      debugPrint('[FCM] device-token registration failed');
    }
  }
}
