import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/push/fcm_service.dart';
import 'package:mobile/features/notifications/data/notifications_repository.dart';

/// Registers the device token with the backend.
/// Call after login succeeds (or on app cold start when already authenticated).
final fcmTokenRegistrar = Provider<FcmTokenRegistrar>((ref) {
  return FcmTokenRegistrar(ref);
});

/// Handles the link between FCM tokens and the notification backend.
class FcmTokenRegistrar {
  FcmTokenRegistrar(this._ref);
  final Ref _ref;

  /// Request permission, grab the token, and POST it to the backend.
  Future<void> register() async {
    try {
      final granted = await FcmService.instance.requestPermission();
      if (!granted) {
        debugPrint('[FCM] permission denied');
        return;
      }

      final token = await FcmService.instance.getToken();
      if (token == null) {
        debugPrint('[FCM] no token available');
        return;
      }

      debugPrint('[FCM] registering token: ${token.substring(0, 20)}...');
      final repo = _ref.read(notificationsRepositoryProvider);
      await repo.registerDeviceToken(token, FcmService.instance.platformLabel);

      // listen for future token refreshes and re-register
      FcmService.instance.onTokenRefresh.listen((newToken) async {
        debugPrint('[FCM] token refreshed, re-registering');
        await repo.registerDeviceToken(newToken, FcmService.instance.platformLabel);
      });
    } catch (e) {
      debugPrint('[FCM] registration error: $e');
    }
  }
}
