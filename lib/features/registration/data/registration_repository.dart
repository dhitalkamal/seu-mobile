import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/error/api_exception.dart';
import 'package:mobile/features/registration/domain/models/registration.dart';
import 'package:mobile/features/registration/domain/models/wallet_pass.dart';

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
      return raw
          .map((e) => Registration.fromJson(e as Map<String, dynamic>))
          .toList();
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
      final res = await _dio.post(
        '/participation/api/v1/registrations/',
        data: body,
      );
      final rawData = res.data['data'];
      if (rawData is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format');
      }
      return rawData;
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
      final rawData = res.data['data'];
      if (rawData is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format');
      }
      return Registration.fromJson(rawData);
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
      final rawData = res.data['data'];
      if (rawData is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format');
      }
      return rawData;
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Fetch a wallet pass for a confirmed registration.
  ///
  /// [passType] must be either 'apple' or 'google'.
  Future<WalletPass> getWalletPass({
    required String registrationId,
    required String passType,
  }) async {
    try {
      final res = await _dio.get(
        '/participation/api/v1/registrations/$registrationId/wallet/$passType/',
      );
      final rawData = res.data['data'];
      if (rawData is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format');
      }
      return WalletPass.fromJson(rawData);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Download the PDF ticket for a registration. Returns raw bytes.
  Future<Uint8List> downloadTicketPdf(String registrationId) async {
    try {
      final r = await _dio.get(
        '/participation/api/v1/registrations/$registrationId/ticket-pdf/',
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(r.data as List<int>);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
