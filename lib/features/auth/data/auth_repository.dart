import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/auth/token_storage.dart';
import 'package:mobile/features/auth/domain/models/user.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.read(apiClientProvider)),
);

class AuthRepository {
  const AuthRepository(this._dio);
  final Dio _dio;

  Future<({AppUser? user, String? userId, bool mfaRequired, String? accessToken, String? refreshToken})> login(
      String email, String password) async {
    try {
      final res = await _dio.post('/iam/api/v1/auth/login/', data: {'email': email, 'password': password});
      final data = unwrapData(res.data as Map<String, dynamic>);
      final mfaRequired = data['mfa_required'] as bool;
      if (mfaRequired) {
        return (user: null, userId: data['user_id'] as String?, mfaRequired: true, accessToken: null, refreshToken: null);
      }
      final access = data['access_token'] as String;
      final refresh = data['refresh_token'] as String;
      await TokenStorage.save(access, refresh);
      final profile = await getProfile();
      return (user: profile, userId: profile.id, mfaRequired: false, accessToken: access, refreshToken: refresh);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<AppUser> register({required String email, required String password, required String confirmPassword, required String firstName, required String lastName}) async {
    try {
      await _dio.post('/iam/api/v1/auth/register/', data: {
        'email': email, 'password': password, 'confirm_password': confirmPassword,
        'first_name': firstName, 'last_name': lastName,
      });
      return AppUser(id: '', email: email, firstName: firstName, lastName: lastName, isEmailVerified: false, mfaEnabled: false, dateJoined: DateTime.now().toIso8601String());
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> verifyEmail(String email, String otp) async {
    try {
      await _dio.post('/iam/api/v1/auth/email/verify/', data: {'email': email, 'otp': otp});
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> resendOTP(String email) async {
    try {
      await _dio.post('/iam/api/v1/auth/email/resend/', data: {'email': email});
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> requestPasswordReset(String email) async {
    try {
      await _dio.post('/iam/api/v1/auth/password/reset/', data: {'email': email});
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> verifyPasswordResetOTP(String email, String otp) async {
    try {
      await _dio.post('/iam/api/v1/auth/password/reset/verify-otp/', data: {'email': email, 'otp': otp});
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> confirmPasswordReset({required String email, required String otp, required String newPassword}) async {
    try {
      await _dio.post('/iam/api/v1/auth/password/reset/confirm/', data: {
        'email': email, 'otp': otp, 'new_password': newPassword, 'confirm_password': newPassword,
      });
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<({String accessToken, String refreshToken, bool isNewUser})> googleSignIn(String idToken) async {
    try {
      final res = await _dio.post('/iam/api/v1/auth/social/google/', data: {'id_token': idToken});
      final data = unwrapData(res.data as Map<String, dynamic>);
      final access = data['access_token'] as String;
      final refresh = data['refresh_token'] as String;
      await TokenStorage.save(access, refresh);
      return (accessToken: access, refreshToken: refresh, isNewUser: data['is_new_user'] as bool);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<({String accessToken, String refreshToken})> mfaChallenge({required String userId, required String code}) async {
    try {
      final res = await _dio.post('/iam/api/v1/auth/mfa/challenge/', data: {'user_id': userId, 'code': code});
      final data = unwrapData(res.data as Map<String, dynamic>);
      final access = data['access_token'] as String;
      final refresh = data['refresh_token'] as String;
      await TokenStorage.save(access, refresh);
      return (accessToken: access, refreshToken: refresh);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> logout() async {
    try {
      final refresh = await TokenStorage.getRefreshToken();
      if (refresh != null) {
        await _dio.post('/iam/api/v1/auth/logout/', data: {'refresh_token': refresh});
      }
    } catch (_) {
    } finally {
      await TokenStorage.clear();
    }
  }

  Future<AppUser> getProfile() async {
    try {
      final res = await _dio.get('/iam/api/v1/profile/me/');
      return AppUser.fromJson(unwrapData(res.data as Map<String, dynamic>));
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<AppUser> updateProfile({
    String? firstName,
    String? lastName,
    String? avatarUrl,
    String? phone,
    String? bio,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (firstName != null) data['first_name'] = firstName;
      if (lastName != null) data['last_name'] = lastName;
      if (avatarUrl != null) data['avatar_url'] = avatarUrl;
      if (phone != null) data['phone'] = phone;
      if (bio != null) data['bio'] = bio;
      final res = await _dio.patch('/iam/api/v1/profile/me/', data: data);
      return AppUser.fromJson(unwrapData(res.data as Map<String, dynamic>));
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> changePassword({required String current, required String newPass}) async {
    try {
      await _dio.post('/iam/api/v1/auth/password/change/', data: {
        'current_password': current, 'new_password': newPass, 'confirm_password': newPass,
      });
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // MFA management
  // ---------------------------------------------------------------------------

  /// Initialises TOTP setup. Returns {secret, provisioning_uri}.
  Future<({String secret, String provisioningUri})> mfaSetup() async {
    try {
      final res = await _dio.post('/iam/api/v1/auth/mfa/setup/');
      final data = unwrapData(res.data as Map<String, dynamic>);
      return (
        secret: data['secret'] as String,
        provisioningUri: data['provisioning_uri'] as String,
      );
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Enables MFA by submitting the first TOTP code. Returns backup codes.
  Future<List<String>> mfaEnable(String code) async {
    try {
      final res = await _dio.post('/iam/api/v1/auth/mfa/enable/', data: {'code': code});
      final data = unwrapData(res.data as Map<String, dynamic>);
      return List<String>.from(data['backup_codes'] as List);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Disables MFA using a live TOTP code or backup code.
  Future<void> mfaDisable(String code) async {
    try {
      await _dio.post('/iam/api/v1/auth/mfa/disable/', data: {'code': code});
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Returns backup-code usage status: {total, used, remaining}.
  Future<Map<String, dynamic>> backupCodesStatus() async {
    try {
      final res = await _dio.get('/iam/api/v1/auth/mfa/backup-codes/status/');
      return unwrapData(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Regenerates backup codes (requires a live TOTP code). Returns new codes.
  Future<List<String>> backupCodesRegenerate(String code) async {
    try {
      final res = await _dio.post('/iam/api/v1/auth/mfa/backup-codes/regenerate/', data: {'code': code});
      final data = unwrapData(res.data as Map<String, dynamic>);
      return List<String>.from(data['backup_codes'] as List);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Session management
  // ---------------------------------------------------------------------------

  /// Lists all active sessions for the current user.
  Future<List<Map<String, dynamic>>> listSessions() async {
    try {
      final res = await _dio.get('/iam/api/v1/auth/sessions/');
      final body = res.data;
      // Handle both list-envelope {"data": [...]} and plain list responses.
      if (body is Map<String, dynamic>) {
        final inner = body['data'];
        if (inner is List) return List<Map<String, dynamic>>.from(inner);
      }
      if (body is List) return List<Map<String, dynamic>>.from(body);
      return [];
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Revokes a specific session by its JTI (JWT token ID).
  Future<void> revokeSession(String jti) async {
    try {
      await _dio.delete('/iam/api/v1/auth/sessions/$jti/');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Account management
  // ---------------------------------------------------------------------------

  /// Permanently deletes the authenticated user's account.
  Future<void> deleteAccount() async {
    try {
      await _dio.delete('/iam/api/v1/profile/me/');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // GDPR
  // ---------------------------------------------------------------------------

  /// Requests a JSON export of all personal data (GDPR Article 20).
  Future<Map<String, dynamic>> gdprExport() async {
    try {
      final res = await _dio.get('/iam/api/v1/gdpr/export/', queryParameters: {'format': 'json'});
      return unwrapData(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Submits a GDPR erasure (right-to-be-forgotten) request.
  Future<void> gdprErasure() async {
    try {
      await _dio.post('/iam/api/v1/gdpr/erasure/');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
