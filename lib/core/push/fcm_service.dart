import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Top-level handler - runs in its own isolate when the app is backgrounded.
@pragma('vm:entry-point')
Future<void> _onBackgroundMessage(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('[FCM] background: ${message.messageId}');
}

/// Singleton service that owns the full FCM lifecycle:
/// init → permission → token registration → foreground display → tap routing.
class FcmService {
  FcmService._();
  static final instance = FcmService._();

  final _messaging = FirebaseMessaging.instance;
  final _localNotifications = FlutterLocalNotificationsPlugin();

  /// Callback invoked when the user taps a notification.
  /// Receives the notification data payload for deep-link routing.
  void Function(Map<String, dynamic> data)? onNotificationTap;

  /// Android notification channel for foreground alerts.
  static const _channel = AndroidNotificationChannel(
    'sansaar_default',
    'Sansaar Notifications',
    description: 'Default notification channel for Sansaar events.',
    importance: Importance.high,
  );

  /// Call once at app startup, after Firebase.initializeApp().
  Future<void> init() async {
    // register background handler
    FirebaseMessaging.onBackgroundMessage(_onBackgroundMessage);

    // create the Android notification channel
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // init local notifications (for foreground display)
    await _localNotifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: _onLocalTap,
    );

    // listen for foreground messages
    FirebaseMessaging.onMessage.listen(_showForeground);

    // handle taps that open the app from a terminated or backgrounded state
    FirebaseMessaging.onMessageOpenedApp.listen(_onRemoteTap);

    // check if app was opened from a terminated notification
    final initial = await _messaging.getInitialMessage();
    if (initial != null) _onRemoteTap(initial);
  }

  /// Request push permission - returns true if granted.
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  /// Returns the current FCM device token, or null if unavailable.
  Future<String?> getToken() => _messaging.getToken();

  /// Stream that fires whenever the FCM token is rotated.
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  /// Detect the platform string for the device-token registration payload.
  String get platformLabel => Platform.isIOS ? 'ios' : 'android';

  // private helpers

  /// Display a foreground message as a local notification.
  void _showForeground(RemoteMessage message) {
    final n = message.notification;
    if (n == null) return;

    _localNotifications.show(
      message.hashCode,
      n.title,
      n.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: message.data.toString(),
    );
  }

  /// Called when user taps a local notification (foreground-shown).
  /// Parses the stored payload back into a map for deep-link routing.
  void _onLocalTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) {
      onNotificationTap?.call({});
      return;
    }
    // payload is stored as the Dart map toString() from _showForeground;
    // try to extract event_id and type with basic string parsing
    final data = <String, String>{};
    final cleaned = payload.replaceAll('{', '').replaceAll('}', '');
    for (final pair in cleaned.split(',')) {
      final parts = pair.trim().split(':');
      if (parts.length == 2) {
        data[parts[0].trim()] = parts[1].trim();
      }
    }
    onNotificationTap?.call(data);
  }

  /// Called when user taps a remote notification (background/terminated).
  void _onRemoteTap(RemoteMessage message) {
    onNotificationTap?.call(message.data);
  }
}
