import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/core/api/api_client.dart';
import 'package:sansaar_mobile/core/error/api_exception.dart';
import 'package:sansaar_mobile/features/registration/domain/models/registration.dart';

final registrationRepositoryProvider = Provider<RegistrationRepository>(
  (ref) => RegistrationRepository(ref.read(apiClientProvider)),
);

class RegistrationRepository {
  const RegistrationRepository(this._dio);
  final Dio _dio;

  /// Fetch all registrations for the authenticated user.
  Future<List<Registration>> listMine() async {
    try {
      final res = await _dio.get('/participation/api/v1/registrations/');
      final raw = (res.data['data'] as List?) ?? [];
      return raw.map((e) => Registration.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Register for an event. Returns either a Registration or WaitlistEntry.
  Future<Map<String, dynamic>> register({
    required String eventId,
    int quantity = 1,
    String? notes,
  }) async {
    try {
      final body = <String, dynamic>{'event_id': eventId, 'quantity': quantity};
      if (notes != null && notes.isNotEmpty) body['notes'] = notes;
      final res = await _dio.post('/participation/api/v1/registrations/', data: body);
      return res.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Cancel a registration by ID.
  Future<Registration> cancel(String registrationId) async {
    try {
      final res = await _dio.post(
        '/participation/api/v1/registrations/cancel/',
        data: {'registration_id': registrationId},
      );
      return Registration.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Check in a registration by code (staff action).
  Future<Map<String, dynamic>> checkIn({
    required String registrationCode,
    String method = 'qr_code',
  }) async {
    try {
      final res = await _dio.post(
        '/participation/api/v1/check-in/',
        data: {'registration_code': registrationCode, 'method': method},
      );
      return res.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
