/// The result of a successfully created payment order.
class OrderResult {
  const OrderResult({
    required this.orderId,
    required this.registrationId,
    required this.registrationCode,
    required this.totalAmount,
    required this.currency,
    required this.status,
    required this.gateway,
  });

  final String orderId;
  final String registrationId;
  final String registrationCode;
  final String totalAmount;
  final String currency;
  final String status;
  final String gateway;

  factory OrderResult.fromOrderAndRegistration({
    required Map<String, dynamic> order,
    required String registrationCode,
  }) =>
      OrderResult(
        orderId: order['id'] as String,
        registrationId: order['registration_id'] as String,
        registrationCode: registrationCode,
        totalAmount: (order['total_amount'] ?? '0').toString(),
        currency: (order['currency'] ?? 'NPR') as String,
        status: (order['status'] ?? 'created') as String,
        gateway: (order['gateway'] ?? '') as String,
      );
}
