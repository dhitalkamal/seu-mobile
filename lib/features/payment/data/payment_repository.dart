import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/api/api_client.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => PaymentRepository(ref.read(apiClientProvider)),
);

class PaymentOrder {
  const PaymentOrder({
    required this.id,
    required this.eventId,
    required this.subtotal,
    required this.totalAmount,
    required this.currency,
    required this.status,
    required this.gateway,
    required this.createdAt,
    this.platformFee,
    this.discountAmount,
  });

  final String id;
  final String eventId;
  final String subtotal;
  final String totalAmount;
  final String currency;
  final String status;
  final String gateway;
  final String createdAt;
  final String? platformFee;
  final String? discountAmount;

  factory PaymentOrder.fromJson(Map<String, dynamic> json) => PaymentOrder(
        id: json['id'] as String,
        eventId: json['event_id'] as String,
        subtotal: json['subtotal'] as String,
        totalAmount: json['total_amount'] as String,
        currency: (json['currency'] as String?) ?? 'NPR',
        status: json['status'] as String,
        gateway: json['gateway'] as String,
        createdAt: json['created_at'] as String,
        platformFee: json['platform_fee'] as String?,
        discountAmount: json['discount_amount'] as String?,
      );
}

class PaymentRepository {
  const PaymentRepository(this._dio);
  final Dio _dio;

  Future<List<PaymentOrder>> listMyOrders() async {
    try {
      final res = await _dio.get('/payment/api/v1/orders/');
      final raw = res.data['data'];
      if (raw is List) {
        return raw.map((e) => PaymentOrder.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
