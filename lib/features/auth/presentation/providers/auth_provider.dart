import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/auth/token_storage.dart';
import 'package:mobile/core/error/api_exception.dart';
import 'package:mobile/core/push/fcm_provider.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/domain/models/user.dart';

/// Holds the currently signed-in user, or null when unauthenticated.
class AuthNotifier extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    final token = await TokenStorage.getAccessToken();
    if (token == null) return null;

    try {
      final profile = await ref.read(authRepositoryProvider).getProfile();
      // re-register push token on cold start (token may have rotated)
      ref.read(fcmTokenRegistrar).register();
      return profile;
    } on ApiException catch (e) {
      // Only clear tokens on definitive auth failures (401/403).
      // Transient errors (network, 5xx, timeout) should NOT wipe the session.
      if (e.statusCode == 401 || e.statusCode == 403) {
        await TokenStorage.clear();
        return null;
      }
      // Rethrow so Riverpod shows error state - user can retry.
      rethrow;
    } catch (_) {
      // Network / timeout / DNS errors - don't clear tokens.
      // Rethrow so the UI can show a retry option.
      rethrow;
    }
  }

  Future<({bool mfaRequired, String? userId})> login(
    String email,
    String password,
  ) async {
    final result = await ref
        .read(authRepositoryProvider)
        .login(email, password);
    if (!result.mfaRequired && result.user != null) {
      state = AsyncData(result.user);
      // register push token after successful login
      ref.read(fcmTokenRegistrar).register();
    }
    return (mfaRequired: result.mfaRequired, userId: result.userId);
  }

  Future<void> completeMfaChallenge(String userId, String code) async {
    await ref
        .read(authRepositoryProvider)
        .mfaChallenge(userId: userId, code: code);
    final profile = await ref.read(authRepositoryProvider).getProfile();
    state = AsyncData(profile);
    // register push token after MFA completes
    ref.read(fcmTokenRegistrar).register();
  }

  Future<void> googleSignIn(String idToken) async {
    await ref.read(authRepositoryProvider).googleSignIn(idToken);
    final profile = await ref.read(authRepositoryProvider).getProfile();
    state = AsyncData(profile);
    // register push token after Google sign-in
    ref.read(fcmTokenRegistrar).register();
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  /// Wipes the local session without calling the logout endpoint.
  ///
  /// Used when a token refresh fails and we need to force the user back
  /// to login without an additional network round-trip.
  void clearSession() {
    state = const AsyncData(null);
  }

  Future<void> refreshProfile() async {
    final profile = await ref.read(authRepositoryProvider).getProfile();
    state = AsyncData(profile);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AppUser?>(
  AuthNotifier.new,
);

/// Convenience selector - true when a user is signed in.
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).valueOrNull != null;
});
