import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/features/registration/data/registration_repository.dart';
import 'package:mobile/features/tickets/data/qr_cache_service.dart';

final offlineCheckInServiceProvider = Provider<OfflineCheckInService>(
  (ref) => OfflineCheckInService(
    qrCache: ref.read(qrCacheServiceProvider),
    registrationRepository: ref.read(registrationRepositoryProvider),
  ),
);

/// Stores check-ins performed while offline and syncs them when connectivity
/// is restored.
///
/// Offline check-in flow:
///   1. Caller confirms the registration code exists in QrCacheService.
///   2. Caller invokes [recordOfflineCheckIn] to persist the local check-in.
///   3. When connectivity resumes, call [syncPendingCheckIns] (e.g. on app
///      resume or after a network request succeeds) to push stored check-ins
///      to the server.
class OfflineCheckInService {
  OfflineCheckInService({
    required QrCacheService qrCache,
    required RegistrationRepository registrationRepository,
  })  : _qrCache = qrCache,
        _repo = registrationRepository;

  static const _pendingKey = 'offline_checkins';

  final QrCacheService _qrCache;
  final RegistrationRepository _repo;

  /// Returns true if [registrationCode] exists in the local QR cache,
  /// indicating the attendee is a valid registrant for one of the cached events.
  Future<bool> isValidOffline(String registrationCode) async {
    final cached = await _qrCache.loadCachedRegistrations();
    return cached.any((r) => r.registrationCode == registrationCode);
  }

  /// Persist a check-in locally. Idempotent - calling twice with the same
  /// code does not create a duplicate entry.
  Future<void> recordOfflineCheckIn(String registrationCode) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = _loadPending(prefs);
    if (existing.any((e) => e['registration_code'] == registrationCode)) {
      // already recorded - nothing to do
      return;
    }
    existing.add({
      'registration_code': registrationCode,
      'checked_in_at': DateTime.now().toIso8601String(),
      'method': 'qr_code_offline',
    });
    await prefs.setString(_pendingKey, jsonEncode(existing));
  }

  /// How many check-ins are waiting to be synced.
  Future<int> pendingCount() async {
    final prefs = await SharedPreferences.getInstance();
    return _loadPending(prefs).length;
  }

  /// Push all pending offline check-ins to the server. Entries that succeed
  /// are removed; entries that fail are left for the next sync attempt.
  ///
  /// Returns the number of entries successfully synced.
  Future<int> syncPendingCheckIns() async {
    final prefs = await SharedPreferences.getInstance();
    final pending = _loadPending(prefs);
    if (pending.isEmpty) return 0;

    final remaining = <Map<String, dynamic>>[];
    int synced = 0;

    for (final entry in pending) {
      final code = entry['registration_code'] as String;
      try {
        await _repo.checkIn(registrationCode: code, method: 'qr_code_offline');
        synced++;
      } catch (_) {
        // keep entry for next attempt - do not silently swallow
        remaining.add(entry);
      }
    }

    await prefs.setString(_pendingKey, jsonEncode(remaining));
    return synced;
  }

  /// Remove all pending offline check-ins (e.g. on logout).
  Future<void> clearPending() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingKey);
  }

  List<Map<String, dynamic>> _loadPending(SharedPreferences prefs) {
    final raw = prefs.getString(_pendingKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }
}
