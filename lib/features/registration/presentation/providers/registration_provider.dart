import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/registration/data/registration_repository.dart';
import 'package:mobile/features/registration/domain/models/registration.dart';
import 'package:mobile/features/tickets/data/qr_cache_service.dart';

/// True when the last registration fetch fell back to local cache (no network).
final isOfflineModeProvider = StateProvider<bool>((_) => false);

/// Provides the authenticated user's registrations.
///
/// On success: caches registration codes in SharedPreferences, clears offline flag.
/// On failure: returns previously-cached registrations for offline QR access, sets offline flag.
final myRegistrationsProvider = FutureProvider<List<Registration>>((ref) async {
  final repo = ref.read(registrationRepositoryProvider);
  final cache = ref.read(qrCacheServiceProvider);

  try {
    final registrations = await repo.listMine();
    await cache.saveRegistrations(registrations);
    // mark online now that we have fresh data
    ref.read(isOfflineModeProvider.notifier).state = false;
    return registrations;
  } catch (_) {
    // network unavailable - serve cached tickets so QR codes still display
    final cached = await cache.loadCachedRegistrations();
    if (cached.isNotEmpty) {
      ref.read(isOfflineModeProvider.notifier).state = true;
      return cached;
    }
    rethrow;
  }
});
