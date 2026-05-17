import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/core/auth/token_storage.dart';
import 'package:sansaar_mobile/features/auth/data/auth_repository.dart';
import 'package:sansaar_mobile/features/auth/domain/models/user.dart';

/// Holds the currently signed-in user, or null when unauthenticated.
class AuthNotifier extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    final token = await TokenStorage.getAccessToken();
    if (token == null) return null;
    try {
      return await ref.read(authRepositoryProvider).getProfile();
    } catch (_) {
      await TokenStorage.clear();
      return null;
    }
  }

  Future<({bool mfaRequired, String? userId})> login(String email, String password) async {
    final result = await ref.read(authRepositoryProvider).login(email, password);
    if (!result.mfaRequired && result.user != null) {
      state = AsyncData(result.user);
    }
    return (mfaRequired: result.mfaRequired, userId: result.userId);
  }

  Future<void> completeMfaChallenge(String userId, String code) async {
    await ref.read(authRepositoryProvider).mfaChallenge(userId: userId, code: code);
    final profile = await ref.read(authRepositoryProvider).getProfile();
    state = AsyncData(profile);
  }

  Future<void> googleSignIn(String idToken) async {
    await ref.read(authRepositoryProvider).googleSignIn(idToken);
    final profile = await ref.read(authRepositoryProvider).getProfile();
    state = AsyncData(profile);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  Future<void> refreshProfile() async {
    final profile = await ref.read(authRepositoryProvider).getProfile();
    state = AsyncData(profile);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AppUser?>(AuthNotifier.new);

/// Convenience selector — true when a user is signed in.
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).valueOrNull != null;
});
