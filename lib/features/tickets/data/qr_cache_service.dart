import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sansaar_mobile/features/registration/domain/models/registration.dart';

final qrCacheServiceProvider = Provider<QrCacheService>((_) => QrCacheService());

/// Caches QR registration codes in SharedPreferences for offline access.
///
/// Call [saveRegistrations] after a successful API fetch.
/// Call [loadCachedRegistrations] when offline to retrieve the last-known state.
class QrCacheService {
  static const _key = 'cached_registrations_v1';

  /// Persist the latest registrations list to local storage.
  Future<void> saveRegistrations(List<Registration> registrations) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      registrations.map((r) => {
        'id': r.id,
        'eventId': r.eventId,
        'registrationCode': r.registrationCode,
        'status': r.status,
        'createdAt': r.createdAt,
        'userId': r.userId,
        'quantity': r.quantity,
      }).toList(),
    );
    await prefs.setString(_key, encoded);
  }

  /// Load the last-saved registrations from local storage.
  /// Returns an empty list if nothing has been cached yet.
  Future<List<Registration>> loadCachedRegistrations() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Registration.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Remove all cached registrations (e.g. on logout).
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
