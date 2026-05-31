import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/error/api_exception.dart';
import 'package:mobile/features/checkout/domain/models/order_result.dart';
import 'package:uuid/uuid.dart';

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => CheckoutRepository(ref.read(apiClientProvider)),
);

/// Handles all payment-related API calls: registration, promo validation, order creation.
class CheckoutRepository {
  const CheckoutRepository(this._dio);
  final Dio _dio;

  /// Register the user for an event and return the registration data.
  Future<Map<String, dynamic>> registerForEvent({
    required String eventId,
    int quantity = 1,
  }) async {
    try {
      final res = await _dio.post(
        '/participation/api/v1/registrations/',
        data: {'event_id': eventId, 'quantity': quantity},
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

  /// Validate a promo code and return discount info if valid.
  Future<Map<String, dynamic>?> validatePromoCode(String code) async {
    try {
      final res = await _dio.get('/payment/api/v1/promo-codes/$code/validate/');
      final rawData = res.data['data'];
      if (rawData == null) return null;
      if (rawData is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format');
      }
      return rawData;
    } on DioException catch (e) {
      if (e.response?.statusCode == 422 || e.response?.statusCode == 404) {
        return null;
      }
      throwApiException(e);
    }
  }

  /// Create a payment order for a confirmed registration.
  Future<OrderResult> createOrder({
    required String eventId,
    required String registrationId,
    required double subtotal,
    required String gateway,
    required String registrationCode,
    String? promoCode,
  }) async {
    try {
      final body = <String, dynamic>{
        'event_id': eventId,
        'registration_id': registrationId,
        'subtotal': subtotal.toStringAsFixed(2),
        'gateway': gateway,
        'idempotency_key': const Uuid().v4(),
        if (promoCode != null && promoCode.isNotEmpty) 'promo_code': promoCode,
      };
      final res = await _dio.post('/payment/api/v1/orders/', data: body);
      final rawData = res.data['data'];
      if (rawData is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format');
      }
      return OrderResult.fromOrderAndRegistration(
        order: rawData,
        registrationCode: registrationCode,
      );
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
