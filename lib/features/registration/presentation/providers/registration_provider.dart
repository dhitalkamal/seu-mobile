import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/features/registration/data/registration_repository.dart';
import 'package:sansaar_mobile/features/registration/domain/models/registration.dart';
import 'package:sansaar_mobile/features/tickets/data/qr_cache_service.dart';

/// Provides the authenticated user's registrations.
///
/// On success: caches registration codes in SharedPreferences.
/// On failure: returns previously-cached registrations for offline QR access.
final myRegistrationsProvider = FutureProvider<List<Registration>>((ref) async {
  final repo = ref.read(registrationRepositoryProvider);
  final cache = ref.read(qrCacheServiceProvider);

  try {
    final registrations = await repo.listMine();
    // cache for offline access immediately after a successful fetch
    await cache.saveRegistrations(registrations);
    return registrations;
  } catch (_) {
    // network unavailable - return cached tickets so QR codes still work
    final cached = await cache.loadCachedRegistrations();
    if (cached.isNotEmpty) return cached;
    rethrow;
  }
});
